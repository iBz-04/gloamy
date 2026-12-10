//! Keeps tool observations in the model context bounded.
//!
//! Long runs fail when raw tool output fills the context window. Two measures
//! from the agent literature are applied: bounded outputs (SWE-agent, arXiv
//! 2405.15793) and masking of older observations while keeping every action
//! (arXiv 2508.21433), which matched LLM summarisation at about half the cost.

use crate::providers::ChatMessage;

/// Largest tool output kept in context, in characters (about 1.5K tokens, so a
/// single result cannot crowd out an 8K-token local model).
const MAX_OUTPUT_CHARS: usize = 6_000;
/// Characters kept from the end of a long output, where errors and summaries sit.
const TAIL_CHARS: usize = 1_500;
/// Tool results kept whole; older results are shortened.
const RECENT_RESULTS_KEPT: usize = 10;
/// Older results are shortened only when this many whole results exist, so the
/// prompt prefix changes in batches and the server's prompt cache keeps working.
const MASK_TRIGGER: usize = 2 * RECENT_RESULTS_KEPT;
/// Characters kept from the start of a shortened result.
const SHORTENED_HEAD_CHARS: usize = 200;
const SHORTENED_MARKER: &str = "[earlier output shortened to save context]";
const PROMPT_MODE_PREFIX: &str = "[Tool results]\n";

/// Returns `output` unchanged when short, otherwise its head and tail with a note
/// telling the model how to see the omitted middle.
pub(crate) fn bound_output(output: &str) -> String {
    let total_chars = output.chars().count();
    if total_chars <= MAX_OUTPUT_CHARS {
        return output.to_string();
    }
    let head: String = output.chars().take(MAX_OUTPUT_CHARS - TAIL_CHARS).collect();
    let tail: String = output.chars().skip(total_chars - TAIL_CHARS).collect();
    let omitted_chars = total_chars - MAX_OUTPUT_CHARS;
    format!(
        "{head}\n[... {omitted_chars} characters omitted; re-run with a narrower command such as grep, head, tail or sed -n to see them ...]\n{tail}"
    )
}

/// Shortens all but the most recent tool results once enough whole results have
/// built up. Assistant messages, and so every action taken, are left untouched.
pub(crate) fn mask_old_results(history: &mut [ChatMessage]) {
    let whole_results: Vec<usize> = history
        .iter()
        .enumerate()
        .filter(|(_, message)| {
            is_tool_result(message) && !message.content.contains(SHORTENED_MARKER)
        })
        .map(|(index, _)| index)
        .collect();
    if whole_results.len() < MASK_TRIGGER {
        return;
    }
    for &index in &whole_results[..whole_results.len() - RECENT_RESULTS_KEPT] {
        let message = &mut history[index];
        if let Some(shortened) = shortened_content(message) {
            message.content = shortened;
        }
    }
}

fn is_tool_result(message: &ChatMessage) -> bool {
    message.role == "tool"
        || (message.role == "user" && message.content.starts_with(PROMPT_MODE_PREFIX))
}

fn shorten(text: &str) -> String {
    let head: String = text.chars().take(SHORTENED_HEAD_CHARS).collect();
    format!("{SHORTENED_MARKER} {head}")
}

/// Native tool messages carry JSON `{tool_call_id, content}`; prompt-mode results
/// are plain text. Returns `None` for a tool message that is not that JSON, which
/// is then left whole rather than corrupted.
fn shortened_content(message: &ChatMessage) -> Option<String> {
    if message.role == "user" {
        let text = message.content.strip_prefix(PROMPT_MODE_PREFIX)?;
        return Some(format!("{PROMPT_MODE_PREFIX}{}", shorten(text)));
    }
    let mut payload: serde_json::Value = serde_json::from_str(&message.content).ok()?;
    let content = payload.get("content")?.as_str()?;
    payload["content"] = serde_json::Value::String(shorten(content));
    Some(payload.to_string())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn native_result(content: &str) -> ChatMessage {
        ChatMessage::tool(
            serde_json::json!({"tool_call_id": "call_1", "content": content}).to_string(),
        )
    }

    #[test]
    fn bound_output_keeps_short_output_unchanged() {
        assert_eq!(bound_output("ok"), "ok");
    }

    #[test]
    fn bound_output_keeps_head_and_tail_of_long_output() {
        let output = format!("{}{}", "a".repeat(10_000), "END");
        let bounded = bound_output(&output);
        assert!(bounded.chars().count() < MAX_OUTPUT_CHARS + 200);
        assert!(bounded.starts_with("aaa"));
        assert!(bounded.ends_with("END"));
        assert!(bounded.contains("4003 characters omitted"));
    }

    #[test]
    fn mask_waits_for_a_full_batch() {
        let mut history: Vec<ChatMessage> = (0..MASK_TRIGGER - 1)
            .map(|_| native_result("data"))
            .collect();
        mask_old_results(&mut history);
        assert!(history
            .iter()
            .all(|message| !message.content.contains(SHORTENED_MARKER)));
    }

    #[test]
    fn mask_shortens_all_but_recent_results_and_keeps_actions() {
        let mut history = vec![ChatMessage::assistant("call shell")];
        history.extend((0..MASK_TRIGGER).map(|index| native_result(&format!("result {index}"))));
        mask_old_results(&mut history);

        assert_eq!(history[0].content, "call shell");
        let shortened = history
            .iter()
            .filter(|message| message.content.contains(SHORTENED_MARKER))
            .count();
        assert_eq!(shortened, MASK_TRIGGER - RECENT_RESULTS_KEPT);
        let payload: serde_json::Value = serde_json::from_str(&history[1].content).unwrap();
        assert_eq!(payload["tool_call_id"], "call_1");
        assert!(history.last().unwrap().content.contains("result 19"));
    }

    #[test]
    fn mask_shortens_prompt_mode_results() {
        let mut history: Vec<ChatMessage> = (0..MASK_TRIGGER)
            .map(|_| ChatMessage::user(format!("{PROMPT_MODE_PREFIX}{}", "x".repeat(500))))
            .collect();
        mask_old_results(&mut history);
        assert!(history[0].content.starts_with(PROMPT_MODE_PREFIX));
        assert!(history[0].content.len() < 300);
    }
}

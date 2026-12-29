//! Notices a tool that keeps failing the same way within one turn.
//!
//! Step repetition is the most common failure in multi-agent traces (arXiv
//! 2503.13657). OpenHands treats three repeats of the same action and error as
//! stuck; the same limit is used here, keyed on the tool and its failure class.

use std::collections::HashMap;

const REPEATED_FAILURE_LIMIT: usize = 3;

#[derive(Default)]
pub(crate) struct RepeatedFailures {
    counts: HashMap<(String, String), usize>,
}

impl RepeatedFailures {
    /// Records one failure and returns a warning each time the count reaches a
    /// multiple of the limit. Keys are tool names and failure classes, both
    /// small fixed sets, so the map stays bounded.
    pub(crate) fn record(&mut self, tool_name: &str, failure_class: &str) -> Option<String> {
        let count = self
            .counts
            .entry((tool_name.to_string(), failure_class.to_string()))
            .or_default();
        *count += 1;
        count.is_multiple_of(REPEATED_FAILURE_LIMIT).then(|| {
            format!(
                "- Stuck: `{tool_name}` has failed {count} times this turn with [{failure_class}]. Do not try it the same way again: change tool or approach, or stop and report the blocker."
            )
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn warns_on_every_third_matching_failure() {
        let mut failures = RepeatedFailures::default();
        assert!(failures.record("shell", "missing_target").is_none());
        assert!(failures.record("shell", "missing_target").is_none());
        assert!(failures
            .record("shell", "missing_target")
            .unwrap()
            .contains("3 times"));
        assert!(failures.record("shell", "missing_target").is_none());
    }

    #[test]
    fn counts_tools_and_classes_separately() {
        let mut failures = RepeatedFailures::default();
        failures.record("shell", "missing_target");
        failures.record("shell", "missing_target");
        assert!(failures.record("shell", "permission_or_policy").is_none());
        assert!(failures.record("file_read", "missing_target").is_none());
    }
}

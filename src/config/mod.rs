pub mod schema;
pub mod traits;

#[allow(unused_imports)]
pub use schema::{
    apply_runtime_proxy_to_builder, build_runtime_proxy_client,
    build_runtime_proxy_client_with_timeouts, runtime_proxy_config, set_runtime_proxy_config,
    AgentConfig, AuditConfig, AutonomyConfig, BrowserComputerUseConfig, BrowserConfig,
    BuiltinHooksConfig, ChannelsConfig, ClassificationRule, ClickAtPreflightMode, ComposioConfig,
    Config, CostConfig, CronConfig, DelegateAgentConfig, DockerRuntimeConfig, EmbeddingRouteConfig,
    EstopConfig, GatewayConfig, GuiApprovalGate, GuiApprovalThreshold, GuiVerificationConfig,
    HardwareConfig, HardwareTransport, HeartbeatConfig, HooksConfig, HttpRequestConfig,
    IdentityConfig, MemoryConfig, ModelRouteConfig, MultimodalConfig, ObservabilityConfig,
    OneConfig, OtpConfig, OtpMethod, PeripheralBoardConfig, PeripheralsConfig, ProxyConfig,
    ProxyScope, QdrantConfig, QueryClassificationConfig, ReliabilityConfig, ResourceLimitsConfig,
    RuntimeConfig, SandboxBackend, SandboxConfig, SchedulerConfig, SecretsConfig, SecurityConfig,
    SkillsConfig, SkillsPromptInjectionMode, StorageConfig, StorageProviderConfig,
    StorageProviderSection, StreamMode, TelegramConfig, TranscriptionConfig, TtsConfig,
    TunnelConfig, VoiceReplyMode, WebFetchConfig, WebSearchConfig, WebhookConfig,
};

pub fn name_and_presence<T: traits::ChannelConfig>(channel: &Option<T>) -> (&'static str, bool) {
    (T::name(), channel.is_some())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reexported_config_default_is_constructible() {
        let config = Config::default();

        assert!(config.default_provider.is_some());
        assert!(config.default_model.is_some());
        assert!(config.default_temperature > 0.0);
    }

    #[test]
    fn reexported_telegram_config_is_constructible() {
        let telegram = TelegramConfig {
            bot_token: "token".into(),
            allowed_users: vec!["alice".into()],
            stream_mode: StreamMode::default(),
            draft_update_interval_ms: 1000,
            interrupt_on_new_message: false,
            mention_only: false,
        };

        assert_eq!(telegram.allowed_users.len(), 1);
    }
}

# frozen_string_literal: true

module AIA
  class ConfigEnvLoader < Anyway::Loaders::Env
    def call(env_prefix:, aia_env: false, **)
      return {} unless aia_env

      env = ENV.to_h
      key = "#{env_prefix}_MCP_SERVERS"
      ignored = env.keys.grep(/\A#{Regexp.escape(key)}(?:__|\z)/)
      return super(env_prefix:) if ignored.empty?

      AIA.debug_warn("Ignoring #{key}. Set mcp_servers in a config file or use --mcp FILE.")
      ignored.each { |name| env.delete(name) }
      values, trace = Anyway::Env.new(type_cast: Anyway::NoCast, env_container: env).fetch_with_trace(env_prefix)
      Anyway::Tracing.current_trace&.merge!(trace)
      values
    end
  end
end

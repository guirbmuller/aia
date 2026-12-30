require 'tmpdir'
require 'ostruct'
require 'robot_lab'
require 'aia/durable_memory'
require 'aia/tool_loader'

Dir.mktmpdir do |socket_dir|
  # An empty private Unix socket directory makes libpq fail immediately.
  # This cannot connect to a developer's local PostgreSQL instance.
  ENV['PGHOST'] = socket_dir
  ENV['HTM_DATABASE__URL'] = "postgresql:///htm_development?host=#{socket_dir}"

  warnings = []
  AIA::Extensions.notifier = ->(line) { warnings << line }
  result = AIA::DurableMemory.start(OpenStruct.new(memory: { durable: true }))
  raise 'durable gem did not load' unless AIA::Extensions.loaded?(:durable)
  raise 'durable memory was activated' if result || AIA::DurableMemory.active? || AIA::Extensions.active?(:durable)
  tools = [RobotLab::RecallKnowledge, RobotLab::RecordKnowledge]
  raise 'durable tools were discovered after the failed probe' unless (AIA::ToolLoader.discover_tools & tools).empty?
  unless warnings.one? && warnings.first.include?(socket_dir) && warnings.first.end_with?(AIA::DurableMemory::OUTCOME)
    raise "expected one connection warning, got #{warnings.inspect}"
  end
  puts warnings.first
end

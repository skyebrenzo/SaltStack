require 'spec_helper'

describe file('/data/filebeat/filebeat.yml') do
  it { should exist }
  it { should be_file }
  it { should be_owned_by 'logstash' }
  it { should be_grouped_into 'logstash' }
  it { should be_mode 640 }
  its(:content) { should match /^filebeat.config.input:/ }
  its(:content) { should match /^  prospectors:/ }
  its(:content) { should match /input_type: log$/ }
  its(:content) { should match /paths:$/ }
  its(:content) { should match /^    - \/data\/filebeat\/log\/\*\.log/ }
  its(:content) { should match /^  registry_file: \/data\/filebeat\/registry/ }
  its(:content) { should match /^logging:/ }
  its(:content) { should match /^  files:/ }
  its(:content) { should match /^    keepfiles: 2/ }
  its(:content) { should match /^    name: filebeat\.log/ }
  its(:content) { should match /^    path: \/data\/filebeat\/log\/filebeat/ }
  its(:content) { should match /^  to_files: true/ }
  its(:content) { should match /^output:/ }
  its(:content) { should match /^  logstash:/ }
  its(:content) { should match /^    host: \[\"collector*com"\] }
  its(:content) { should match /^    worker: 2/ }
end

require 'beaker-rspec'
require 'securerandom'

def test_settings
  RSpec.configuration.test_settings
end

RSpec.configure do |c|
  c.add_setting :test_settings, :default => {}
end

files_dir = ENV['files_dir'] || '/tmp/puppet-elasticsearch'

proxy_host = ENV['BEAKER_PACKAGE_PROXY'] || ''

if !proxy_host.empty?
  gem_proxy = "http_proxy=#{proxy_host}" unless proxy_host.empty?

  hosts.each do |host|
    on host, "echo 'export http_proxy='#{proxy_host}'' >> /root/.bashrc"
    on host, "echo 'export https_proxy='#{proxy_host}'' >> /root/.bashrc"
    on host, "echo 'export no_proxy=\"localhost,127.0.0.1,localaddress,.localdomain.com,#{host.name}\"' >> /root/.bashrc"
  end
else
  gem_proxy = ''
end

hosts.each do |host|
  # Install Puppet
  install_puppet_agent_on(host)
  on host, "mkdir -p #{host['distmoduledir']}"

  if fact('osfamily') == 'Suse'
    install_package host, 'rubygems ruby-devel augeas-devel libxml2-devel'
    on host, "#{gem_proxy} gem install ruby-augeas --no-ri --no-rdoc"
  end

  case fact('osfamily')
    when 'RedHat'
      scp_to(host, "#{files_dir}/elasticsearch-8.12.0-x86_64.rpm", '/tmp/elasticsearch-8.12.0-x86_64.rpm')
    when 'Debian'
      scp_to(host, "#{files_dir}/elasticsearch-8.12.0-amd64.deb", '/tmp/elasticsearch-8.12.0-amd64.deb')
    when 'Suse'
      scp_to(host, "#{files_dir}/elasticsearch-8.12.0-x86_64.rpm", '/tmp/elasticsearch-8.12.0-x86_64.rpm')
  end

  # on debian/ubuntu nodes ensure we get the latest info
  if fact('osfamily') == 'Debian'
    on host, "apt-get update"
  end

end

RSpec.configure do |c|
  # Project root
  proj_root = File.expand_path(File.join(File.dirname(__FILE__), '..'))

  # Readable test descriptions
  c.formatter = :documentation

  # Configure all nodes in nodeset
  c.before :suite do
    # Install module and dependencies
    puppet_module_install(:source => proj_root, :module_name => 'elasticsearch')
    hosts.each do |host|

      copy_hiera_data_to(host, 'spec/fixtures/hiera/hieradata/')
      on host, puppet('module', 'install', 'puppetlabs-java'), { :acceptable_exit_codes => [0, 1] }
      on host, puppet('module', 'install', 'puppetlabs-stdlib'), { :acceptable_exit_codes => [0, 1] }

      if fact('osfamily') == 'Debian'
        on host, puppet('module', 'install', 'puppetlabs-apt'), { :acceptable_exit_codes => [0, 1] }
      end
      if fact('osfamily') == 'Suse'
        on host, puppet('module', 'install', 'darin-zypprepo'), { :acceptable_exit_codes => [0, 1] }
      end

    end
  end
end

require_relative 'spec_acceptance_common'

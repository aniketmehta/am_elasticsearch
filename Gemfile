source 'https://rubygems.org'

puppetversion = ENV['PUPPET_VERSION'] || '~> 7.0'
gem 'puppet', puppetversion, :require => false

group :development, :test do
  gem 'rake', '~> 13.0'
  gem 'rspec', '~> 3.12'
  gem 'rspec-puppet', '~> 4.0'
  gem 'rspec-puppet-facts', '~> 3.0'
  gem 'puppetlabs_spec_helper', '~> 7.0'
  gem 'puppet-lint', '~> 4.0'
  gem 'puppet-syntax', '~> 4.0'
  gem 'metadata-json-lint', '~> 4.0'
  gem 'webmock', '~> 3.18'
end

group :acceptance do
  gem 'beaker', '~> 5.0'
  gem 'beaker-rspec', '~> 8.0'
  gem 'beaker-puppet', '~> 3.0'
  gem 'docker-api', '~> 2.0'
end

group :debug do
  gem 'pry'
end

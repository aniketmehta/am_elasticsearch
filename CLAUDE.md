# CLAUDE.md

## Project Overview

Puppet module (`elasticsearch/elasticsearch` v1.0.0) for managing Elasticsearch nodes. It handles package installation, configuration, service management, plugins, index templates, and multi-instance setups across RedHat, Debian, SuSE, and Darwin platforms.

**Primary language:** Puppet DSL with Ruby for custom types, providers, functions, and facts.

## Repository Structure

```
manifests/          # Puppet classes and defined types
  init.pp           # Main elasticsearch class (entry point)
  params.pp         # OS-specific parameter defaults
  instance.pp       # Per-instance resource definition
  config.pp         # Configuration management
  package.pp        # Package installation
  repo.pp           # Repository management (apt/yum/zypper)
  service/          # Service management (init.pp, systemd.pp)
  plugin.pp         # Plugin management
  template.pp       # Index template management
  python.pp, ruby.pp # Client library management
lib/
  facter/           # Custom facts (es_facts.rb)
  puppet/
    parser/functions/ # Custom Puppet functions (array_suffix.rb)
    provider/       # Custom providers (es_instance_conn_validator/tcp_port.rb)
    type/           # Custom types (es_instance_conn_validator.rb)
templates/          # ERB templates for config files (elasticsearch.yml, etc.)
spec/
  classes/          # Unit tests for classes
  defines/          # Unit tests for defined types
  facts/            # Unit tests for custom facts
  acceptance/       # Acceptance tests (beaker/Docker-based)
```

## Development Commands

All tasks are run via `rake` (defined in `Rakefile`):

```bash
# Install dependencies
bundle install

# Lint Puppet manifests
bundle exec rake lint

# Check syntax
bundle exec rake syntax

# Run unit tests
bundle exec rake spec

# Run acceptance tests (requires Docker)
bundle exec rake acceptance

# CI sequence (what Travis runs)
bundle exec rake lint && bundle exec rake syntax && bundle exec rake spec
```

## Testing

### Unit Tests (`spec/classes/`, `spec/defines/`, `spec/facts/`)
- Framework: `rspec-puppet` with `puppetlabs_spec_helper`
- File naming: `NNN_description_spec.rb` (numbered for ordering)
- Hiera data in `spec/fixtures/hiera/` with config at `spec/fixtures/hiera/hiera.yaml`
- Test fixtures (dependent modules) defined in `.fixtures.yml`

### Acceptance Tests (`spec/acceptance/`)
- Framework: `beaker` + `beaker-rspec` running in Docker containers
- OS nodesets in `spec/acceptance/nodesets/`
- Shared config in `spec/spec_acceptance_common.rb`

### Writing Tests
- Place class specs in `spec/classes/`, define specs in `spec/defines/`
- Use `let(:facts)` for OS-specific fact overrides
- Follow existing patterns: `describe 'elasticsearch', :type => 'class' do ... end`

## Code Conventions

### Puppet Manifests
- Uses Puppet 3.x parameterized classes with inheritance from `elasticsearch::params`
- Extensive parameter validation via stdlib (`validate_bool`, `validate_hash`, `validate_string`)
- Resource ordering with Puppet anchors (`anchor { 'elasticsearch::begin': }`)
- Platform logic uses `case $::osfamily` for Debian/RedHat/Suse/Darwin
- Supports Hiera-driven resource creation via `create_resources()`

### Disabled Lint Checks
The following `puppet-lint` checks are disabled (see `Rakefile`):
- `80chars` — line length not enforced
- `class_inherits_from_params_class`
- `class_parameter_defaults`
- `documentation`
- `single_quote_string_with_variables`

### Ruby Code (types, providers, functions, facts)
- Custom types go in `lib/puppet/type/`
- Providers in `lib/puppet/provider/<type_name>/`
- Parser functions in `lib/puppet/parser/functions/`
- Custom facts in `lib/facter/`

## Dependencies

### Module Dependencies
- `puppetlabs/stdlib` (>= 3.2.0, < 5.0.0) — required
- `puppetlabs/java` — optional, for Java installation
- `puppetlabs/apt` — optional, for Debian repo management
- `darin/zypprepo` — optional, for SuSE repo management

### Ruby/Gem Dependencies (development)
- `puppet` ~> 3.7.0
- `rspec-puppet`, `rspec` ~> 3.0
- `puppetlabs_spec_helper`
- `puppet-lint`, `puppet-syntax`
- `beaker`, `beaker-rspec` (acceptance testing)
- `webmock` (HTTP mocking)
- See `Gemfile` for full list

## CI/CD

Travis CI (`.travis.yml`):
- Ruby versions: 1.8.7, 1.9.3, 2.0.0
- Tests against Puppet 3.2.0 through 3.6.0
- Pipeline: `lint → syntax → spec`

## Supported Platforms

RedHat/CentOS (5–7), OracleLinux (5–7), Scientific Linux (5–7), Debian (6–7), Ubuntu (10.04, 12.04, 14.04), OpenSuSE (12, 13).

## Key Files

| File | Purpose |
|------|---------|
| `Modulefile` | Module metadata (name, version, deps) |
| `metadata.json` | Extended metadata (OS support, authors) |
| `.fixtures.yml` | Test fixture module dependencies |
| `Gemfile` | Ruby gem dependencies |
| `Rakefile` | Rake task definitions |
| `.travis.yml` | CI configuration |
| `CONTRIBUTING.md` | Contribution guidelines and CLA requirements |
| `CHANGELOG.md` | Version history |

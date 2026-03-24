# CLAUDE.md

## Project Overview

Puppet module (`aniketmehta-elasticsearch` v2.0.0) for managing Elasticsearch nodes. It handles package installation, configuration, service management, plugins, index templates, and multi-instance setups across RedHat, Debian, SuSE, and Darwin platforms.

**Primary language:** Puppet DSL with Ruby for custom types, providers, functions, and facts.
**Requires:** Puppet 7+ and stdlib 5+.

## Repository Structure

```
manifests/          # Puppet classes and defined types
  init.pp           # Main elasticsearch class (entry point, typed parameters)
  params.pp         # OS-specific parameter defaults (uses structured facts)
  instance.pp       # Per-instance resource definition
  config.pp         # Configuration management
  package.pp        # Package installation
  repo.pp           # Repository management (apt/yum/zypper, HTTPS)
  service/          # Service management (init.pp, systemd.pp)
  plugin.pp         # Plugin management
  template.pp       # Index template management (input-validated)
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
.github/workflows/  # GitHub Actions CI configuration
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

# CI sequence (what GitHub Actions runs)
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
- Uses Puppet 7+ native type declarations on all parameters (String, Boolean, Hash, Optional, Variant)
- Uses structured facts (`$facts['os']['family']`, `$facts['kernel']`, etc.)
- Uses `lookup()` for Hiera data (not deprecated `hiera_hash()`)
- Uses native `'key' in $hash` syntax (not deprecated `has_key()`)
- Resource ordering with Puppet anchors (`anchor { 'elasticsearch::begin': }`)
- Platform logic uses `case $facts['os']['family']` for Debian/RedHat/Suse
- Supports Hiera-driven resource creation via `create_resources()`
- All repo URLs use HTTPS; download tools enforce SSL certificate verification
- Template names and hosts are validated against injection patterns

### Disabled Lint Checks
The following `puppet-lint` checks are disabled (see `Rakefile`):
- `class_inherits_from_params_class` — used by design for param inheritance
- `single_quote_string_with_variables` — intentional in some contexts

### Ruby Code (types, providers, functions, facts)
- Custom types go in `lib/puppet/type/`
- Providers in `lib/puppet/provider/<type_name>/`
- Parser functions in `lib/puppet/parser/functions/`
- Custom facts in `lib/facter/`
- Ruby style enforced via `.rubocop.yml`

## Dependencies

### Module Dependencies
- `puppetlabs/stdlib` (>= 5.0.0, < 10.0.0) — required
- `puppetlabs/java` — optional, for Java installation
- `puppetlabs/apt` — optional, for Debian repo management
- `darin/zypprepo` — optional, for SuSE repo management

### Ruby/Gem Dependencies (development)
- `puppet` ~> 7.0 (or set via PUPPET_VERSION env var)
- `rspec-puppet` ~> 4.0, `rspec` ~> 3.12
- `puppetlabs_spec_helper` ~> 7.0
- `puppet-lint` ~> 4.0, `puppet-syntax` ~> 4.0
- `beaker` ~> 5.0, `beaker-rspec` ~> 8.0 (acceptance testing)
- See `Gemfile` for full list

## CI/CD

GitHub Actions (`.github/workflows/ci.yml`):
- Lint job: puppet-lint + puppet-syntax on Ruby 3.2
- Unit test matrix: Puppet 7/8 on Ruby 3.1/3.2
- Acceptance tests: run on push to master

## Supported Platforms

RedHat/CentOS (7–9), OracleLinux (7–9), Scientific (7), Debian (10–12), Ubuntu (20.04, 22.04, 24.04), OpenSuSE (15).

## Key Files

| File | Purpose |
|------|---------|
| `Modulefile` | Module metadata (name, version, deps) |
| `metadata.json` | Extended metadata (OS support, authors) |
| `.fixtures.yml` | Test fixture module dependencies |
| `Gemfile` | Ruby gem dependencies |
| `Rakefile` | Rake task definitions |
| `.github/workflows/ci.yml` | GitHub Actions CI configuration |
| `.rubocop.yml` | Ruby code style configuration |
| `CONTRIBUTING.md` | Contribution guidelines and CLA requirements |
| `CHANGELOG.md` | Version history |

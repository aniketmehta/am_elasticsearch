require 'spec_helper'

describe 'elasticsearch::service::init', :type => 'define' do

  let :facts do {
    :operatingsystem => 'CentOS',
    :kernel => 'Linux',
    :osfamily => 'RedHat',
    :operatingsystemmajrelease => 6,
    :scenario => '',
    :common => ''
  } end

  let(:title) { 'es-01' }
  let(:pre_condition) { 'class {"elasticsearch": config => { "node" => {"name" => "test" }}}' }

  context "Setup service" do

    let :params do {
      :ensure => 'present',
      :status => 'enabled',
      :service_ensure => 'running',
      :service_enable => true
    } end

    it { is_expected.to contain_elasticsearch__service__init('es-01') }
    it { is_expected.to contain_service('elasticsearch-instance-es-01').with(:ensure => 'running', :enable => true) }
  end

  context "Remove service" do

    let :params do {
      :ensure => 'absent',
      :service_ensure => 'stopped',
      :service_enable => false
    } end

    it { is_expected.to contain_elasticsearch__service__init('es-01') }
    it { is_expected.to contain_service('elasticsearch-instance-es-01').with(:ensure => 'stopped', :enable => false) }
  end

  context "unmanaged" do
      let :params do {
        :ensure => 'present',
	:status => 'unmanaged',
	:service_ensure => undef,
	:service_enable => false
      } end

    it { is_expected.to contain_elasticsearch__service__init('es-01') }
      it { is_expected.not_to contain_service('elasticsearch-instance-es-01') }
      it { is_expected.not_to contain_file('/etc/init.d/elasticsearch-es-01') }
      it { is_expected.not_to contain_file('/etc/sysconfig/elasticsearch-es-01') }

  end

  context "Defaults file" do

    context "Set via file" do
      let :params do {
        :ensure => 'present',
	:status => 'enabled',
	:service_ensure => 'running',
	:service_enable => true,
	:init_defaults_file => 'puppet:///path/to/initdefaultsfile'
      } end

      it { is_expected.to contain_file('/etc/sysconfig/elasticsearch-es-01').with(:source => 'puppet:///path/to/initdefaultsfile', :notify => 'Service[elasticsearch-instance-es-01]', :before => 'Service[elasticsearch-instance-es-01]') }
    end

    context "Set via hash" do
      let :params do {
        :ensure => 'present',
	:status => 'enabled',
	:service_ensure => 'running',
	:service_enable => true,
	:init_defaults => {'ES_HOME' => '/usr/share/elasticsearch' }
      } end

      it { is_expected.to contain_augeas('defaults_es-01').with(:incl => '/etc/sysconfig/elasticsearch-es-01', :changes => "set ES_GROUP 'elasticsearch'\nset ES_HOME '/usr/share/elasticsearch'\nset ES_USER 'elasticsearch'\nset MAX_OPEN_FILES '65535'\n", :notify => 'Service[elasticsearch-instance-es-01]', :before => 'Service[elasticsearch-instance-es-01]') }
    end

    context "No restart when 'restart_on_change' is false" do
      let(:pre_condition) { 'class {"elasticsearch": config => { "node" => {"name" => "test" }}, restart_on_change => false } ' }

      context "Set via file" do
        let :params do {
          :ensure => 'present',
	  :status => 'enabled',
	  :service_ensure => 'running',
	  :service_enable => true,
	  :init_defaults_file => 'puppet:///path/to/initdefaultsfile'
        } end

        it { is_expected.to contain_file('/etc/sysconfig/elasticsearch-es-01').with(:source => 'puppet:///path/to/initdefaultsfile', :notify => nil, :before => 'Service[elasticsearch-instance-es-01]') }
      end

      context "Set via hash" do
        let :params do {
          :ensure => 'present',
  	  :status => 'enabled',
  	  :service_ensure => 'running',
  	  :service_enable => true,
  	  :init_defaults => {'ES_HOME' => '/usr/share/elasticsearch' }
        } end

        it { is_expected.to contain_augeas('defaults_es-01').with(:incl => '/etc/sysconfig/elasticsearch-es-01', :changes => "set ES_GROUP 'elasticsearch'\nset ES_HOME '/usr/share/elasticsearch'\nset ES_USER 'elasticsearch'\nset MAX_OPEN_FILES '65535'\n", :notify => nil, :before => 'Service[elasticsearch-instance-es-01]') }
      end

    end

  end

  context "Init file" do
    let(:pre_condition) { 'class {"elasticsearch": config => { "node" => {"name" => "test" }} } ' }

    context "Via template" do
      let :params do {
        :ensure => 'present',
	:status => 'enabled',
	:service_ensure => 'running',
	:service_enable => true,
	:init_template => 'elasticsearch/etc/init.d/elasticsearch.RedHat.erb'
      } end

      it { is_expected.to contain_file('/etc/init.d/elasticsearch-es-01').with(:notify => 'Service[elasticsearch-instance-es-01]', :before => 'Service[elasticsearch-instance-es-01]') }
    end

    context "No restart when 'restart_on_change' is false" do
      let(:pre_condition) { 'class {"elasticsearch": config => { "node" => {"name" => "test" }}, restart_on_change => false } ' }

      let :params do {
        :ensure => 'present',
	:status => 'enabled',
	:service_ensure => 'running',
	:service_enable => true,
	:init_template => 'elasticsearch/etc/init.d/elasticsearch.RedHat.erb'
      } end

      it { is_expected.to contain_file('/etc/init.d/elasticsearch-es-01').with(:notify => nil, :before => 'Service[elasticsearch-instance-es-01]') }

    end

  end

end

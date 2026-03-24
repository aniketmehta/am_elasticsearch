require 'spec_helper'

describe 'elasticsearch::service', :type => 'define' do

  let(:title) { 'es-01' }

  context "on RedHat 6 (init provider)" do
    let :facts do {
      :operatingsystem => 'CentOS',
      :kernel => 'Linux',
      :osfamily => 'RedHat',
      :operatingsystemmajrelease => 6,
      :scenario => '',
      :common => ''
    } end

    let(:pre_condition) { 'class {"elasticsearch": config => { "node" => {"name" => "test" }}}' }

    context "with status enabled" do
      let :params do {
        :ensure => 'present',
        :status => 'enabled'
      } end

      it { is_expected.to contain_elasticsearch__service('es-01') }
      it { is_expected.to contain_elasticsearch__service__init('es-01') }
      it { is_expected.to contain_service('elasticsearch-instance-es-01').with(:ensure => 'running', :enable => true) }
    end

    context "with status disabled" do
      let :params do {
        :ensure => 'present',
        :status => 'disabled'
      } end

      it { is_expected.to contain_service('elasticsearch-instance-es-01').with(:ensure => 'stopped', :enable => false) }
    end

    context "with status running" do
      let :params do {
        :ensure => 'present',
        :status => 'running'
      } end

      it { is_expected.to contain_service('elasticsearch-instance-es-01').with(:ensure => 'running', :enable => false) }
    end

    context "with status unmanaged" do
      let :params do {
        :ensure => 'present',
        :status => 'unmanaged'
      } end

      it { is_expected.not_to contain_service('elasticsearch-instance-es-01') }
    end

    context "with ensure absent" do
      let :params do {
        :ensure => 'absent'
      } end

      it { is_expected.to contain_service('elasticsearch-instance-es-01').with(:ensure => 'stopped', :enable => false) }
    end

    context "with invalid status" do
      let :params do {
        :ensure => 'present',
        :status => 'invalid_status'
      } end

      it { is_expected.to compile.and_raise_error(/is an unknown service status value/) }
    end
  end

  context "on OpenSuSE (systemd provider)" do
    let :facts do {
      :operatingsystem => 'OpenSuSE',
      :kernel => 'Linux',
      :osfamily => 'Suse',
      :operatingsystemmajrelease => 15,
      :scenario => '',
      :common => ''
    } end

    let(:pre_condition) { 'class {"elasticsearch": config => { "node" => {"name" => "test" }}}' }

    context "with status enabled" do
      let :params do {
        :ensure => 'present',
        :status => 'enabled'
      } end

      it { is_expected.to contain_elasticsearch__service('es-01') }
      it { is_expected.to contain_elasticsearch__service__systemd('es-01') }
      it { is_expected.to contain_service('elasticsearch-instance-es-01').with(:ensure => 'running', :enable => true, :provider => 'systemd') }
    end

    context "with status disabled" do
      let :params do {
        :ensure => 'present',
        :status => 'disabled'
      } end

      it { is_expected.to contain_service('elasticsearch-instance-es-01').with(:ensure => 'stopped', :enable => false, :provider => 'systemd') }
    end

    context "with ensure absent" do
      let :params do {
        :ensure => 'absent'
      } end

      it { is_expected.to contain_service('elasticsearch-instance-es-01').with(:ensure => 'stopped', :enable => false, :provider => 'systemd') }
    end
  end

end

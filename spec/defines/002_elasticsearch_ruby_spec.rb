require 'spec_helper'

describe 'elasticsearch::ruby', :type => 'define' do

  let :facts do {
    :operatingsystem => 'CentOS',
    :kernel => 'Linux',
    :osfamily => 'RedHat'
  } end

  [ 'tire', 'stretcher', 'elastic_searchable', 'elasticsearch', 'flex'].each do |rubylib|

    context "installation of library #{rubylib}" do

      let(:title) { rubylib }

      it { is_expected.to contain_elasticsearch__ruby(rubylib) }
      it { is_expected.to contain_package("ruby_#{rubylib}").with(:provider => 'gem', :name => rubylib) }

    end

  end

end

require 'spec_helper'

describe 'array_suffix' do

  context 'with suffix argument' do
    it 'appends suffix to each element' do
      is_expected.to run.with_params(['a', 'b', 'c'], 'p').and_return(['ap', 'bp', 'cp'])
    end

    it 'handles path suffixes' do
      is_expected.to run.with_params(['/var/lib/data01', '/var/lib/data02'], '/es-01').and_return(['/var/lib/data01/es-01', '/var/lib/data02/es-01'])
    end

    it 'handles empty array' do
      is_expected.to run.with_params([], 'suffix').and_return([])
    end

    it 'handles single element array' do
      is_expected.to run.with_params(['single'], '_suffix').and_return(['single_suffix'])
    end

    it 'converts non-string elements to strings' do
      is_expected.to run.with_params([1, 2, 3], '_num').and_return(['1_num', '2_num', '3_num'])
    end

    it 'handles empty suffix' do
      is_expected.to run.with_params(['a', 'b'], '').and_return(['a', 'b'])
    end
  end

  context 'without suffix argument' do
    it 'converts elements to strings' do
      is_expected.to run.with_params([1, 2, 3]).and_return(['1', '2', '3'])
    end

    it 'returns string elements unchanged' do
      is_expected.to run.with_params(['a', 'b', 'c']).and_return(['a', 'b', 'c'])
    end

    it 'handles empty array' do
      is_expected.to run.with_params([]).and_return([])
    end
  end

end

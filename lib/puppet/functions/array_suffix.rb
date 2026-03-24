# Applies a suffix to all elements in an array.
#
# @example
#   array_suffix(['a', 'b', 'c'], 'p')
#   # Returns: ['ap', 'bp', 'cp']
#
Puppet::Functions.create_function(:array_suffix) do
  # @param array The array of elements to suffix.
  # @param suffix The suffix string to append to each element.
  # @return [Array<String>] The array with suffix applied to each element.
  dispatch :array_suffix do
    param 'Array', :array
    param 'String', :suffix
    return_type 'Array[String]'
  end

  # @param array The array of elements to convert to strings.
  # @return [Array<String>] The array with elements converted to strings.
  dispatch :array_suffix_no_suffix do
    param 'Array', :array
    return_type 'Array[String]'
  end

  def array_suffix(array, suffix)
    array.map { |element| "#{element}#{suffix}" }
  end

  def array_suffix_no_suffix(array)
    array.map(&:to_s)
  end
end

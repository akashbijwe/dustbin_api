Dir.glob(Rails.root.join('lib/core_ext/**/*.rb')).sort.each do |filename|
  require filename
end
Pod::Spec.new do |s|
  s.name             = 'ascend_native'
  s.version          = '1.0.0'
  s.summary          = 'Native scheduling, alarm, widget and sensor bridge for Ascend.'
  s.homepage         = 'https://example.invalid'
  s.license          = { :type => 'Proprietary' }
  s.author           = 'Ascend'
  s.source           = { :path => '.' }
  s.source_files     = 'ascend_native/Sources/ascend_native/**/*.swift'
  s.resource_bundles = { 'ascend_native_ascend_native' => ['ascend_native/Sources/ascend_native/Resources/*'] }
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.swift_version    = '5.9'
end

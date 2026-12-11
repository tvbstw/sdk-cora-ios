Pod::Spec.new do |s|
  s.name         = 'CORAIdentitySDK'
  s.version      = '1.4.0'
  s.summary      = 'CORA identity and event tracking SDK for iOS and tvOS.'
  s.homepage     = 'https://github.com/tvbstw/sdk-cora-ios'
  s.license      = { :type => 'Proprietary', :text => 'Copyright TVBS. All rights reserved. See LICENSE in https://github.com/tvbstw/sdk-cora-ios.' }
  s.author       = { 'TVBS' => 'https://github.com/tvbstw' }
  s.source       = { :http => "https://github.com/tvbstw/sdk-cora-ios/releases/download/#{s.version}/CORAIdentitySDK.xcframework.zip" }

  s.ios.deployment_target = '13.0'
  s.tvos.deployment_target = '15.0'
  s.swift_version = '5.0'

  s.vendored_frameworks = 'CORAIdentitySDK.xcframework'
  s.ios.frameworks = 'Foundation', 'UIKit', 'WebKit', 'Security', 'Network', 'CryptoKit', 'AdSupport', 'AppTrackingTransparency'
  s.tvos.frameworks = 'Foundation', 'UIKit', 'Security', 'Network', 'CryptoKit', 'AdSupport', 'AppTrackingTransparency'
end

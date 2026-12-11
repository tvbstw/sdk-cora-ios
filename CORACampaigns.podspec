Pod::Spec.new do |s|
  s.name         = 'CORACampaigns'
  s.version      = '1.4.0'
  s.summary      = 'CORA in-app campaign rendering for iOS and tvOS.'
  s.homepage     = 'https://github.com/tvbstw/sdk-cora-ios'
  s.license      = { :type => 'Proprietary', :text => 'Copyright TVBS. All rights reserved. See LICENSE in https://github.com/tvbstw/sdk-cora-ios.' }
  s.author       = { 'TVBS' => 'https://github.com/tvbstw' }
  s.source       = { :http => "https://github.com/tvbstw/sdk-cora-ios/releases/download/#{s.version}/CORACampaigns.xcframework.zip" }

  s.ios.deployment_target = '13.0'
  s.tvos.deployment_target = '15.0'
  s.swift_version = '5.0'

  s.vendored_frameworks = 'CORACampaigns.xcframework'
  s.ios.frameworks = 'Foundation', 'UIKit', 'SafariServices'
  s.tvos.frameworks = 'Foundation', 'UIKit'
  s.dependency 'CORAIdentitySDK', "#{s.version}"
end

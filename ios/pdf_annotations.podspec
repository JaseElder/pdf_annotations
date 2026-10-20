#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint pdf_annotations.podspec` to validate before publishing.
#
require 'yaml'

pubspec_path = File.expand_path('../pubspec.yaml', File.dirname(__FILE__))
pubspec = YAML.load_file(pubspec_path)

Pod::Spec.new do |s|
  s.name             = 'pdf_annotations'
  s.version          = pubspec['version'].to_s.split('+').first
  s.summary          = 'A Flutter plugin for adding annotations to PDFs.'
  s.description      = pubspec['description']
  s.homepage         = pubspec['homepage']
  s.license          = { :type => 'BSD-3-Clause', :file => '../LICENSE' }
  s.author           = { 'Louche Industries Ltd' => 'jase.elder@gmail.com' }
  s.source           = { :git => 'https://github.com/JaseElder/pdf_annotations.git', :tag => s.version.to_s }
  s.source_files = 'pdf_annotations/Sources/pdf_annotations/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'pdf_annotations_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end

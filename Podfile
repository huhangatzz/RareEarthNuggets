# Uncomment the next line to define a global platform for your project
IOS_DEPLOYMENT_TARGET = '13.0'.freeze

platform :ios, IOS_DEPLOYMENT_TARGET

target 'RareEarthNuggets' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for RareEarthNuggets

 # Rx Core https://github.com/ReactiveX/RxSwift
  pod 'RxSwift'
  # 做 UIKit 绑定
  pod 'RxCocoa'
  # 增加操作符
  pod 'RxSwiftExt'
  # 自动管理订阅生命周期
  pod 'NSObject+Rx'
  # 多 Section 分组、差分局部刷新动画
  pod 'RxDataSources'
  # RxGesture是手势库
  pod 'RxGesture'
  # 可以做主题优化
  pod 'RxTheme'
  
  
  # 网络
  pod 'Moya/RxSwift'
  # Image
  pod 'Kingfisher'
  
  
  # UI
  # 提示
  pod 'SVProgressHUD'
  # 键盘
  pod 'IQKeyboardManagerSwift'
  # 布局工具
  pod 'SnapKit'
  # 刷新
  pod 'MJRefresh'
  # 轮播图
  pod 'FSPagerView'
  # 文本跑马灯
  pod 'MarqueeLabel'
  # 分段视图
  pod 'JXSegmentedView'
  # 提示
  pod 'Toast-Swift'
  
  
  # 轻量级缓存
  pod 'MMKV'
  pod 'JWNetAutoCache' # 网页缓存
  
  
  # 日志打印与跟踪
  pod 'CocoaLumberjack/Swift'
  # 用于日志压缩为zip
  pod 'SSZipArchive'
  
  
  # 调试
  # 展示左侧小浮球查看接口调用
  pod 'CocoaDebug', :configurations => ['Debug']

end

post_install do |installer|
  # 1) Keep every pod compatible with the app's deployment target.
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      if config.build_settings['IPHONEOS_DEPLOYMENT_TARGET']
        begin
          current = Gem::Version.new(config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'])
          if current < Gem::Version.new(IOS_DEPLOYMENT_TARGET)
            config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = IOS_DEPLOYMENT_TARGET
          end
        rescue
          # If parsing fails, fall back to the app deployment target.
          config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = IOS_DEPLOYMENT_TARGET
        end
      else
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = IOS_DEPLOYMENT_TARGET
      end

      # 2) Disable Bitcode for pod targets to avoid bitcode-related override issues
      config.build_settings['ENABLE_BITCODE'] = 'NO'
    end
  end

  # 3) Prevent "Target overrides the 'ENABLE_BITCODE' build setting" warnings by making
  # app/user project targets use $(inherited) for ENABLE_BITCODE (so CocoaPods xcconfigs are authoritative)
  installer.aggregate_targets.each do |aggregate|
    project = aggregate.user_project
    project.targets.each do |user_target|
      user_target.build_configurations.each do |config|
        config.build_settings['ENABLE_BITCODE'] = '$(inherited)'
      end
    end
  end
  
  # 通过打印RxSwift.Resources.total表示当前的RxSwift中资源使用情况
  # https://juejin.cn/post/7088692280852217887
  # https://www.jianshu.com/p/671a68870bdf
  # Preserve existing behavior for RxSwift tracing flag
  installer.pods_project.targets.each do |target|
    if target.name == 'RxSwift'
      target.build_configurations.each do |config|
        if config.name == 'Debug'
          flags = config.build_settings['OTHER_SWIFT_FLAGS'] || ['$(inherited)']
          flags = flags.split if flags.is_a?(String)
          flags << '-D' unless flags.include?('-D')
          flags << 'TRACE_RESOURCES' unless flags.include?('TRACE_RESOURCES')
          config.build_settings['OTHER_SWIFT_FLAGS'] = flags
        end
      end
    end
  end
end

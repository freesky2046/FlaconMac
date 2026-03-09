//
//  AppDelegate.swift
//  FlaconMac
//
//  Created by 周明 on 2026/3/9.
//

import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    @IBOutlet var window: NSWindow!


    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // 设置主窗口的内容视图控制器
        let mainVC = MainViewController()
        window.contentViewController = mainVC
        
        // 可选：设置窗口大小和标题
        window.title = "FlaconMac"
        window.setContentSize(NSSize(width: 1190, height: 920))
        window.center()
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }


}


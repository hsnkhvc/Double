// swift-tools-version: 5.9

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "RealQuest",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "RealQuest",
            targets: ["AppModule"],
            bundleIdentifier: "com.hsnkhvc.realquest",
            teamIdentifier: "",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .asset("AppIcon"),
            accentColor: .asset("AccentColor"),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ],
            capabilities: [
                .locationWhenInUse(purposeString: "Tamamladığın keşif görevlerini haritana eklemek için konumunu kullanırız."),
                .camera(purposeString: "Tamamladığın görevin fotoğrafını anı defterine eklemek için kamerayı kullanırız.")
            ],
            appCategory: .lifestyle
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "."
        )
    ]
)

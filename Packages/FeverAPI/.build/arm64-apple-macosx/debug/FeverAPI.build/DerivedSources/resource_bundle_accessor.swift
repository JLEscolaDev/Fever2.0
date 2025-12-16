import Foundation

extension Foundation.Bundle {
    static let module: Bundle = {
        let mainPath = Bundle.main.bundleURL.appendingPathComponent("FeverAPI_FeverAPI.bundle").path
        let buildPath = "/Users/jle/projects/Projects/FeverDemo/Fever2.0/Packages/FeverAPI/.build/arm64-apple-macosx/debug/FeverAPI_FeverAPI.bundle"

        let preferredBundle = Bundle(path: mainPath)

        guard let bundle = preferredBundle ?? Bundle(path: buildPath) else {
            // Users can write a function called fatalError themselves, we should be resilient against that.
            Swift.fatalError("could not load resource bundle: from \(mainPath) or \(buildPath)")
        }

        return bundle
    }()
}
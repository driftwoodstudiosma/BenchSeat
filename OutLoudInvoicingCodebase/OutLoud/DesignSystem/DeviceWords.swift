import UIKit

/// The device's own name for itself in messages: "your iPhone", "your iPad" (ERR-05).
/// For wording only. Layout never reads the device (ADAPT-05).
enum DeviceWords {
    static var name: String { UIDevice.current.localizedModel }
}

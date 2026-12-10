import Foundation

/// Saves a screenshot to the Desktop as a PNG file named after the moment it is saved, with the 24-hour time first so screenshots sort by name in the order they were taken, and the same time with AM or PM after it for reading. An existing file is never replaced. Whether it was saved.
enum DesktopScreenshot {
    static func save(_ png: Data) -> Bool {
        guard let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first else { return false }
        let file = desktop.appending(path: "\(name(at: .now)).png")
        return (try? png.write(to: file, options: .withoutOverwriting)) != nil
    }

    private static func name(at moment: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "'Screenshot' yyyy-MM-dd 'at' HH.mm.ss '('h.mm a')'"
        return formatter.string(from: moment)
    }
}

import Foundation

/// Saves a screenshot to the Desktop as a PNG file named after the moment it is saved, with the 24-hour time first so screenshots sort by name in the order they were taken, and the same time with AM or PM after it for reading. An existing file is never replaced. The file it was saved to, or nothing when it could not be saved.
enum DesktopScreenshot {
    static func save(_ png: Data) -> URL? {
        guard let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first else { return nil }
        let file = desktop.appending(path: "\(name(at: .now)).png")
        guard (try? png.write(to: file, options: .withoutOverwriting)) != nil else { return nil }
        return file
    }

    private static func name(at moment: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "'Screenshot' yyyy-MM-dd 'at' HH.mm.ss '('h.mm a')'"
        return formatter.string(from: moment)
    }
}

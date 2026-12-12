import Foundation
import MachO

private typealias DebugMenuItemMetatypeGetter = @convention(c) () -> UnsafeRawPointer

enum DebugMenuItemScanner {
    private typealias Entry = (key: String, fileID: String, type: any DebugMenuItem.Type)

    static func shouldScanImage(flags: UInt32) -> Bool {
        // Menu entries live in app, framework and test images outside the dyld shared cache.
        (flags & UInt32(MH_DYLIB_IN_CACHE)) == 0
    }

    static func scan() -> [any DebugMenuItem.Type] {
        var results: [Entry] = []
        let count = _dyld_image_count()

        for index in 0..<count {
            guard let rawHeader = _dyld_get_image_header(index),
                  shouldScanImage(flags: rawHeader.pointee.flags) else {
                continue
            }

            let header = UnsafePointer<mach_header_64>(OpaquePointer(rawHeader))
            readSection(header: header, into: &results)
        }

        // Separate files may declare private types with the same qualified name.
        results.sort { ($0.key, $0.fileID) < ($1.key, $1.fileID) }
        return results.map(\.type)
    }

    private static func readSection(header: UnsafePointer<mach_header_64>, into results: inout [Entry]) {
        var size: UInt = 0
        guard let sectionData = getsectiondata(header, "__DATA_CONST", "__debug_menu_kit", &size),
              size > 0 else {
            return
        }

        let itemSize = MemoryLayout<DebugMenuItemMetatypeGetter>.stride
        let count = Int(size) / itemSize
        let rawPointer = UnsafeRawPointer(sectionData)

        for index in 0..<count {
            let getter = rawPointer.load(
                fromByteOffset: index * itemSize,
                as: DebugMenuItemMetatypeGetter.self
            )
            let typePointer = getter()
            let itemType = unsafeBitCast(typePointer, to: Any.Type.self)
            if let metadata = itemType as? any _DebugMenuEntryMetadata.Type {
                results.append((metadata.sortKey, metadata.fileID, metadata.itemType))
            } else if let legacy = itemType as? any DebugMenuItem.Type {
                // Older frameworks emit the menu metatype directly, without a key.
                results.append(("", "", legacy))
            }
        }
    }
}

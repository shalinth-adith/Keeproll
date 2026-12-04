import CoreGraphics
import Foundation
import Testing
@testable import Tidykeep

/// Plain photos (a clear sky, a wall, a pocket shot) have no edges and dHash to about zero.
/// They used to be suggested as "out of focus" and matched as copies of one another, and
/// both feed "Select recommended". Statistics below are measured from the fixture photos.
struct PlainPhotoTests {
    private let config = SimilarityConfig.standard
    private let sky = ExposureStats(mean: 212, standardDeviation: 8, p98: 213, maximum: 220, saturation: 59)
    private let pocket = ExposureStats(mean: 6, standardDeviation: 0, p98: 6, maximum: 6)
    private let moon = ExposureStats(mean: 12, standardDeviation: 21, p98: 10, maximum: 250, litPerTenThousand: 90, saturation: 10)
    private let scene = ExposureStats(mean: 93, standardDeviation: 49, p98: 152, maximum: 200, saturation: 33)

    private func photo(_ id: String, _ stats: ExposureStats?, hash: UInt64 = 0, sharpness: Float = 0.3,
                       at seconds: TimeInterval = 0, favorite: Bool = false) -> AssetFeatures {
        var f = features(id, at: seconds, hash: hash, sharpness: sharpness, favorite: favorite)
        f.exposure = stats
        return f
    }

    @Test func plainPhotosAreNeverCalledBlurry() {
        #expect(!photo("sky", sky, sharpness: 0.147).isBlurry(config))
        #expect(!photo("pocket", pocket, sharpness: 0.08).isBlurry(config))
    }

    @Test func blurredScenesStillAre() {
        #expect(photo("soft", scene, sharpness: 0.142).isBlurry(config))
        #expect(!photo("sharp", scene, sharpness: 0.31).isBlurry(config))
        #expect(!photo("loved", scene, sharpness: 0.142, favorite: true).isBlurry(config))
    }

    @Test func unrelatedPlainPhotosAreNotCopies() {
        let grouper = SimilarityGrouper()
        grouper.add(photo("sky", sky, at: 0))
        grouper.add(photo("pocket", pocket, at: 100_000))
        grouper.add(photo("moon", moon, hash: 0x3, at: 200_000))
        #expect(grouper.groups().isEmpty)
    }

    @Test func sameHashWithDifferentLightIsNotACopy() {
        let grouper = SimilarityGrouper()
        let night = ExposureStats(mean: 30, standardDeviation: 20, p98: 90, maximum: 200, saturation: 5)
        grouper.add(photo("day", scene, hash: 0xF0F0, at: 0))
        grouper.add(photo("night", night, hash: 0xF0F0, at: 100_000))
        #expect(grouper.groups().isEmpty)
    }

    @Test func aResavedCopyIsStillFound() {
        let grouper = SimilarityGrouper()
        let copy = ExposureStats(mean: 101, standardDeviation: 48, p98: 160, maximum: 204, saturation: 31)
        grouper.add(photo("original", scene, hash: 0xF0F0, at: 0))
        grouper.add(photo("copy", copy, hash: 0xF0F1, at: 100_000))
        #expect(grouper.groups().map { Set($0.memberIDs) } == [["original", "copy"]])
        #expect(grouper.groups().first?.isExactDuplicate == true)
    }
}

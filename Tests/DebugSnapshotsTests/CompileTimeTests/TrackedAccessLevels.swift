public import DebugSnapshots

private struct FileprivateValue {}

@DebugSnapshot public struct PublicTrackedAccessStruct {
  @DebugSnapshotTracked(.public) private var query = ""
  @DebugSnapshotTracked(DebugSnapshotAccessLevel.public) private var page = 0
  @DebugSnapshotTracked(.fileprivate) private var fileprivateValue = FileprivateValue()
  @DebugSnapshotTracked(.private) private var privateValue = FileprivateValue()
  @DebugSnapshotTracked private var nestedFileprivate = NestedFileprivate()
  @DebugSnapshotTracked private var nestedFileprivates: [NestedFileprivate] = []
  @DebugSnapshotTracked private var optionalNestedFileprivate: NestedFileprivate?

  fileprivate struct NestedFileprivate {}
}

@DebugSnapshot public final class PublicTrackedAccessClass {
  @DebugSnapshotTracked(.public) private var query = ""
  @DebugSnapshotTracked(.fileprivate) private var fileprivateValue = FileprivateValue()
  @DebugSnapshotTracked private var nestedFileprivate = NestedFileprivate()

  fileprivate struct NestedFileprivate {}
}

@inlinable
public func publicTrackedAccessSnapshotsCompile(
  _ structure: PublicTrackedAccessStruct,
  _ object: PublicTrackedAccessClass
) {
  _ = snap(structure).query
  _ = snap(structure).page
  _ = snap(object).query
}

private func internalTrackedSnapshotsCompile() {
  _ = snap(PublicTrackedStruct()).count
  _ = snap(PublicTrackedClass()).count
}

#if os(macOS)
  import DebugSnapshotsMacros
  import MacroTesting
  import SnapshotTesting
  import Testing

  @Suite(
    .macros(
      [DebugSnapshotMacro.self],
      record: .failed
    )
  )
  struct DebugSnapshotsMacroTests {
    @Test func basics() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          private var count: Int
          var title: String
          var onChange: (Int) -> Void
          @DebugSnapshotIgnored var ignored: UUID

          init(count: Int, title: String, onChange: @escaping (Int) -> Void, ignored: UUID) {
            self.count = count
            self.title = title
            self.onChange = onChange
            self.ignored = ignored
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotIgnored
          private var count: Int
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((String).self)
          var title: String
          @DebugSnapshotIgnored
          var onChange: (Int) -> Void
          @DebugSnapshotIgnored var ignored: UUID

          init(count: Int, title: String, onChange: @escaping (Int) -> Void, ignored: UUID) {
            self.count = count
            self.title = title
            self.onChange = onChange
            self.ignored = ignored
          }

          public struct DebugSnapshotValue {
            public var title: String
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(title: String) {
              self._snapshot = DebugSnapshotValue(title: title)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(title: value.title)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(title: value.title)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func trackedComputedProperty() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotTracked
          var doubledCount: Int {
            count * 2
          }
          var count: Int

          init(count: Int) {
            self.count = count
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotTracked
          var doubledCount: Int {
            count * 2
          }
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          init(count: Int) {
            self.count = count
          }

          public struct DebugSnapshotValue {
            public var doubledCount: Int
            public var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(doubledCount: Int, count: Int) {
              self._snapshot = DebugSnapshotValue(doubledCount: doubledCount, count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(doubledCount: value.doubledCount, count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(doubledCount: value.doubledCount, count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func trackedPrivateProperty() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotTracked private var count: Int
          private var title: String

          init(count: Int, title: String) {
            self.count = count
            self.title = title
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotTracked private var count: Int
          @DebugSnapshotIgnored
          private var title: String

          init(count: Int, title: String) {
            self.count = count
            self.title = title
          }

          public struct DebugSnapshotValue {
            internal var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            internal init(count: Int) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func trackedPropertyExplicitAccessLevel() {
      assertMacro {
        """
        @DebugSnapshot
        public struct Feature {
          @DebugSnapshotTracked(.public) private var query = ""
          @DebugSnapshotTracked(DebugSnapshots.DebugSnapshotAccessLevel.package) private var page = 0
          @DebugSnapshotTracked(.fileprivate) private var cache = Cache()
          @DebugSnapshotTracked(.private) private var token: Token
        }
        """
      } expansion: {
        """
        public struct Feature {
          @DebugSnapshotTracked(.public) private var query = ""
          @DebugSnapshotTracked(DebugSnapshots.DebugSnapshotAccessLevel.package) private var page = 0
          @DebugSnapshotTracked(.fileprivate) private var cache = Cache()
          @DebugSnapshotTracked(.private) private var token: Token

          public struct DebugSnapshot: CustomReflectable, DebugSnapshots.DebugSnapshotConvertible {
            @DebugSnapshots._Snap public var query = DebugSnapshots._snapshotDefault("")
            @DebugSnapshots._Snap package var page = DebugSnapshots._snapshotDefault(0)
            @DebugSnapshots._Snap fileprivate var cache = DebugSnapshots._snapshotDefault(Cache())
            @DebugSnapshots._Snap fileprivate var token = DebugSnapshots._snapshotType((Token).self)
            public var customMirror: Mirror {
              Mirror(self, children: ["query": query as Any, "page": page as Any, "cache": cache as Any, "token": token as Any], displayStyle: .struct)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              var snapshot = value
              snapshot.query = DebugSnapshots._debugSnapshot(value.query, visitor: &visitor)
              snapshot.page = DebugSnapshots._debugSnapshot(value.page, visitor: &visitor)
              snapshot.cache = DebugSnapshots._debugSnapshot(value.cache, visitor: &visitor)
              snapshot.token = DebugSnapshots._debugSnapshot(value.token, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: Feature, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            var snapshot = DebugSnapshot()
            snapshot.query = DebugSnapshots._debugSnapshot(value.query, visitor: &visitor)
            snapshot.page = DebugSnapshots._debugSnapshot(value.page, visitor: &visitor)
            snapshot.cache = DebugSnapshots._debugSnapshot(value.cache, visitor: &visitor)
            snapshot.token = DebugSnapshots._debugSnapshot(value.token, visitor: &visitor)
            return snapshot
          }
        }

        extension Feature: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func trackedPropertyNestedFileprivateType() {
      assertMacro {
        """
        @DebugSnapshot
        public final class FeatureModel {
          @DebugSnapshotTracked private var filter: Filter
          @DebugSnapshotTracked private var filters: [FeatureModel.Filter] = []
          @DebugSnapshotTracked private var sort = Sort.ascending
          @DebugSnapshotTracked(.internal) private var explicitSort = Sort.ascending

          init(filter: Filter) {
            self.filter = filter
          }

          fileprivate struct Filter {}
          fileprivate enum Sort {
            case ascending
          }
        }
        """
      } expansion: {
        #"""
        public final class FeatureModel {
          @DebugSnapshotTracked private var filter: Filter
          @DebugSnapshotTracked private var filters: [FeatureModel.Filter] = []
          @DebugSnapshotTracked private var sort = Sort.ascending
          @DebugSnapshotTracked(.internal) private var explicitSort = Sort.ascending

          init(filter: Filter) {
            self.filter = filter
          }

          fileprivate struct Filter {}
          fileprivate enum Sort {
            case ascending
          }

          public struct DebugSnapshotValue {
            fileprivate var filter: Filter
            fileprivate var filters: [FeatureModel.Filter] = []
            fileprivate var sort: _$DebugSnapshotWitness.Fileprivate.sort = Sort.ascending
            internal var explicitSort: _$DebugSnapshotWitness.Internal.explicitSort = Sort.ascending
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            fileprivate init(filter: Filter, filters: [FeatureModel.Filter] = [], sort: _$DebugSnapshotWitness.Fileprivate.sort = Sort.ascending, explicitSort: _$DebugSnapshotWitness.Internal.explicitSort = Sort.ascending) {
              self._snapshot = DebugSnapshotValue(filter: filter, filters: filters, sort: sort, explicitSort: explicitSort)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(filter: value.filter, filters: value.filters, sort: value.sort, explicitSort: value.explicitSort)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(filter: value.filter, filters: value.filters, sort: value.sort, explicitSort: value.explicitSort)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }

          public enum _$DebugSnapshotWitness {
            fileprivate protocol FileprivateTypes {
              associatedtype sort
              static var sortType: sort.Type {
                get
              }
            }
            fileprivate enum Fileprivate: FileprivateTypes {
              fileprivate static let sortType = DebugSnapshots._memberType(\FeatureModel.sort)
            }
            internal protocol InternalTypes {
              associatedtype explicitSort
              static var explicitSortType: explicitSort.Type {
                get
              }
            }
            internal enum Internal: InternalTypes {
              internal static let explicitSortType = DebugSnapshots._memberType(\FeatureModel.explicitSort)
            }
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }

    @Test func trackedPropertyNestedPrivateType() {
      assertMacro {
        """
        @DebugSnapshot
        public struct Feature {
          @DebugSnapshotTracked private var filter: Filter?
          private struct Filter {}
        }
        """
      } diagnostics: {
        """
        @DebugSnapshot
        public struct Feature {
          @DebugSnapshotTracked private var filter: Filter?
                                                    ┬──────
                                                    ╰─ 🛑 'filter' cannot be tracked because its type uses private type 'Filter'
                                                       ✏️ Make 'Filter' fileprivate
          private struct Filter {}
        }
        """
      } fixes: {
        """
        @DebugSnapshot
        public struct Feature {
          @DebugSnapshotTracked private var filter: Filter?
          fileprivate struct Filter {}
        }
        """
      } expansion: {
        """
        public struct Feature {
          @DebugSnapshotTracked private var filter: Filter?
          fileprivate struct Filter {}

          public struct DebugSnapshot: CustomReflectable, DebugSnapshots.DebugSnapshotConvertible {
            @DebugSnapshots._Snap fileprivate var filter = DebugSnapshots._snapshotDefault(nil as Filter?)
            public var customMirror: Mirror {
              Mirror(self, children: ["filter": filter as Any], displayStyle: .struct)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              var snapshot = value
              snapshot.filter = DebugSnapshots._debugSnapshot(value.filter, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: Feature, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            var snapshot = DebugSnapshot()
            snapshot.filter = DebugSnapshots._debugSnapshot(value.filter, visitor: &visitor)
            return snapshot
          }
        }

        extension Feature: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func underscoredPropertyIgnoredByDefault() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          var count: Int
          var _cache: Int

          init(count: Int, _cache: Int) {
            self.count = count
            self._cache = _cache
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int
          @DebugSnapshotIgnored
          var _cache: Int

          init(count: Int, _cache: Int) {
            self.count = count
            self._cache = _cache
          }

          public struct DebugSnapshotValue {
            public var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func mainActor() {
      assertMacro {
        """
        @MainActor
        @DebugSnapshot
        final class FeatureModel {
          var count: Int

          init(count: Int) {
            self.count = count
          }
        }
        """
      } expansion: {
        """
        @MainActor
        final class FeatureModel {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          init(count: Int) {
            self.count = count
          }

          public struct DebugSnapshotValue {
            public var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: @MainActor DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func alreadyConforms() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel: DebugSnapshotConvertible {
          var count: Int

          init(count: Int) {
            self.count = count
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel: DebugSnapshotConvertible {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          init(count: Int) {
            self.count = count
          }

          public struct DebugSnapshotValue {
            public var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }
        """
      }
    }

    @Test func alreadyConformsMainActor() {
      assertMacro {
        """
        @DebugSnapshot
        @MainActor
        final class FeatureModel: @MainActor DebugSnapshotConvertible {
          var count: Int

          init(count: Int) {
            self.count = count
          }
        }
        """
      } expansion: {
        """
        @MainActor
        final class FeatureModel: @MainActor DebugSnapshotConvertible {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          init(count: Int) {
            self.count = count
          }

          public struct DebugSnapshotValue {
            public var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }
        """
      }
    }

    @Test func emptyClass() {
      assertMacro {
        """
        @DebugSnapshot
        final class EmptyModel {
          init() {}
        }
        """
      } expansion: {
        """
        final class EmptyModel {
          init() {}

          public struct DebugSnapshotValue {

          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init() {
              self._snapshot = DebugSnapshotValue()
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: EmptyModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension EmptyModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func privateTypeUsesFileprivateMembers() {
      assertMacro {
        """
        @DebugSnapshot
        private final class FeatureModel {
          var count: Int

          init(count: Int) {
            self.count = count
          }
        }
        """
      } expansion: {
        """
        private final class FeatureModel {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          init(count: Int) {
            self.count = count
          }

          public struct DebugSnapshotValue {
            public var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func privateContainerUsesFileprivateMembers() {
      assertMacro {
        """
        private struct Parent {
          @DebugSnapshot
          final class FeatureModel {
            var count: Int

            init(count: Int) {
              self.count = count
            }
          }
        }
        """
      } expansion: {
        """
        private struct Parent {
          final class FeatureModel {
            @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
            var count: Int

            init(count: Int) {
              self.count = count
            }

            public struct DebugSnapshotValue {
              public var count: Int
            }

            public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
              public var _snapshot: DebugSnapshotValue
              public var _originIdentifier: ObjectIdentifier?
              public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
              public init(count: Int) {
                self._snapshot = DebugSnapshotValue(count: count)
              }
              public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
                if let existing: DebugSnapshot = visitor.lookup(value) {
                  return existing
                }
                let snapshot = DebugSnapshot(count: value.count)
                snapshot._originIdentifier = value._originIdentifier
                visitor.register(value, snapshot: snapshot)
                return snapshot
              }
            }

            public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = ObjectIdentifier(value)
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }
        }

        extension Parent.FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func defaultLiteral() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          var count = 0
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: 0))
          var count = 0

          public struct DebugSnapshotValue {
            public var count = 0
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int = 0) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsProperty() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child
          var count: Int

          init(child: Child, count: Int) {
            self.child = child
            self.count = count
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          init(child: Child, count: Int) {
            self.child = child
            self.count = count
          }

          public struct DebugSnapshotValue {
            public var child: Child.DebugSnapshot
            public var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child.DebugSnapshot, count: Int) {
              self._snapshot = DebugSnapshotValue(child: child, count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsOptionalConvertibleProperty() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child?
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child?

          public struct DebugSnapshotValue {
            public var child: Child.DebugSnapshot?
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child.DebugSnapshot? = nil) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsConvertiblePrivateProperty() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible private var child: Child
          private var count: Int

          init(child: Child, count: Int) {
            self.child = child
            self.count = count
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible private var child: Child
          @DebugSnapshotIgnored
          private var count: Int

          init(child: Child, count: Int) {
            self.child = child
            self.count = count
          }

          public struct DebugSnapshotValue {
            internal var child: Child.DebugSnapshot
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            internal init(child: Child.DebugSnapshot) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsValueInheritsSendableNotHashable() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel: Hashable, Sendable {
          var count: Int

          init(count: Int) {
            self.count = count
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel: Hashable, Sendable {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          init(count: Int) {
            self.count = count
          }

          public struct DebugSnapshotValue: Sendable {
            public var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsValueInheritsSendableOnly() {
      assertMacro {
        """
        @DebugSnapshot
        struct FeatureModel: Sendable {
          var count: Int
        }
        """
      } expansion: {
        """
        struct FeatureModel: Sendable {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          public struct DebugSnapshot: Sendable, CustomReflectable, DebugSnapshots.DebugSnapshotConvertible {
            @DebugSnapshots._Snap public var count = DebugSnapshots._snapshotType((Int).self)
            public var customMirror: Mirror {
              Mirror(self, children: ["count": count as Any], displayStyle: .struct)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              var snapshot = value
              snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            var snapshot = DebugSnapshot()
            snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsValueInheritsUncheckedSendable() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel: @unchecked Sendable {
          var count: Int
        }
        """
      } expansion: {
        """
        final class FeatureModel: @unchecked Sendable {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          public struct DebugSnapshotValue: @unchecked Sendable {
            public var count: Int
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsValueInheritsIdentifiableWhenIDIncluded() {
      assertMacro {
        """
        @DebugSnapshot
        struct FeatureModel: Identifiable {
          var id: UUID
          var count: Int
        }
        """
      } expansion: {
        """
        struct FeatureModel: Identifiable {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((UUID).self)
          var id: UUID
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          public struct DebugSnapshot: Identifiable, CustomReflectable, DebugSnapshots.DebugSnapshotConvertible {
            @DebugSnapshots._Snap public var id = DebugSnapshots._snapshotType((UUID).self)
            @DebugSnapshots._Snap public var count = DebugSnapshots._snapshotType((Int).self)
            public var customMirror: Mirror {
              Mirror(self, children: ["id": id as Any, "count": count as Any], displayStyle: .struct)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              var snapshot = value
              snapshot.id = DebugSnapshots._debugSnapshot(value.id, visitor: &visitor)
              snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            var snapshot = DebugSnapshot()
            snapshot.id = DebugSnapshots._debugSnapshot(value.id, visitor: &visitor)
            snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsValueDoesNotInheritIdentifiableWhenIDExcluded() {
      assertMacro {
        """
        @DebugSnapshot
        struct FeatureModel: Identifiable {
          @DebugSnapshotIgnored var id: UUID
          var count: Int
        }
        """
      } expansion: {
        """
        struct FeatureModel: Identifiable {
          @DebugSnapshotIgnored var id: UUID
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int

          public struct DebugSnapshot: CustomReflectable, DebugSnapshots.DebugSnapshotConvertible {
            @DebugSnapshots._Snap public var count = DebugSnapshots._snapshotType((Int).self)
            public var customMirror: Mirror {
              Mirror(self, children: ["count": count as Any], displayStyle: .struct)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              var snapshot = value
              snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            var snapshot = DebugSnapshot()
            snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsPropertyInitializerWithExplicitType() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = Child()
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = Child()

          public struct DebugSnapshotValue {
            public var child: Child.DebugSnapshot = DebugSnapshots.snap(Child() as Child)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child.DebugSnapshot = DebugSnapshots.snap(Child() as Child)) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsPropertyInitializerRewritesSelf() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = Self.makeChild()

          static func makeChild() -> Child {
            Child()
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = Self.makeChild()

          static func makeChild() -> Child {
            Child()
          }

          public struct DebugSnapshotValue {
            public var child: Child.DebugSnapshot = DebugSnapshots.snap(FeatureModel.makeChild() as Child)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child.DebugSnapshot = DebugSnapshots.snap(FeatureModel.makeChild() as Child)) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsPropertyInitializerStaticShorthand() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = .make()
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = .make()

          public struct DebugSnapshotValue {
            public var child: Child.DebugSnapshot = DebugSnapshots.snap(.make() as Child)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child.DebugSnapshot = DebugSnapshots.snap(.make() as Child)) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsPropertyInitializerStaticShorthandOptional() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child? = .make()
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child? = .make()

          public struct DebugSnapshotValue {
            public var child: Child.DebugSnapshot? = DebugSnapshots.snap(.make() as Child?)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child.DebugSnapshot? = DebugSnapshots.snap(.make() as Child?)) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsPropertyInitializerStaticShorthandDoubleOptional() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child?? = .make()
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child?? = .make()

          public struct DebugSnapshotValue {
            public var child: Child.DebugSnapshot?? = DebugSnapshots.snap(.make() as Child??)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child.DebugSnapshot?? = DebugSnapshots.snap(.make() as Child??)) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsPropertyInitializerRewritesNestedSelfTypeReferences() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = Factory<Self>.make()
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = Factory<Self>.make()

          public struct DebugSnapshotValue {
            public var child: Child.DebugSnapshot = DebugSnapshots.snap(Factory<FeatureModel>.make() as Child)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child.DebugSnapshot = DebugSnapshots.snap(Factory<FeatureModel>.make() as Child)) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsPropertyInitializerNestedImplicitMemberUnchanged() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: ChildContainer = ChildContainer(child: .make())
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: ChildContainer = ChildContainer(child: .make())

          public struct DebugSnapshotValue {
            public var child: ChildContainer.DebugSnapshot = DebugSnapshots.snap(ChildContainer(child: .make()) as ChildContainer)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: ChildContainer.DebugSnapshot = DebugSnapshots.snap(ChildContainer(child: .make()) as ChildContainer)) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsPropertyInitializerClosureInvocationRewritesSelf() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = { Self.makeChild() }()

          static func makeChild() -> Child {
            Child()
          }
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var child: Child = { Self.makeChild() }()

          static func makeChild() -> Child {
            Child()
          }

          public struct DebugSnapshotValue {
            public var child: Child.DebugSnapshot = DebugSnapshots.snap({
                FeatureModel.makeChild()
              }() as Child)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child.DebugSnapshot = DebugSnapshots.snap({
                  FeatureModel.makeChild()
                }() as Child)) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsConvertibleArrayDefaultsToEmpty() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var counters: [Counter] = []
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var counters: [Counter] = []

          public struct DebugSnapshotValue {
            public var counters: [Counter.DebugSnapshot] = DebugSnapshots.snap([] as [Counter])
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(counters: [Counter.DebugSnapshot] = DebugSnapshots.snap([] as [Counter])) {
              self._snapshot = DebugSnapshotValue(counters: counters)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.counters = DebugSnapshots._debugSnapshot(value.counters, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.counters = DebugSnapshots._debugSnapshot(value.counters, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func DebugSnapshotsConvertibleSetDefaultsToEmpty() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var counterSet: Set<Counter> = []
        }
        """
      } expansion: {
        """
        final class FeatureModel {
          @DebugSnapshotConvertible var counterSet: Set<Counter> = []

          public struct DebugSnapshotValue {
            public var counterSet: Set<Counter>.DebugSnapshot = DebugSnapshots.snap([] as Set<Counter>)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(counterSet: Set<Counter>.DebugSnapshot = DebugSnapshots.snap([] as Set<Counter>)) {
              self._snapshot = DebugSnapshotValue(counterSet: counterSet)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.counterSet = DebugSnapshots._debugSnapshot(value.counterSet, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.counterSet = DebugSnapshots._debugSnapshot(value.counterSet, visitor: &visitor)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func enumBasics() {
      assertMacro {
        """
        @DebugSnapshot
        enum FeatureAction {
          case increment
          @DebugSnapshotConvertible
          case decrement(Bar)
          case update(id: Int, name: String)
          case log((String) -> Void)
          case _secret(SecretData)
        }
        """
      } expansion: {
        """
        enum FeatureAction {
          @DebugSnapshotTracked
          case increment
          @DebugSnapshotConvertible
          case decrement(Bar)
          @DebugSnapshotTracked
          case update(id: Int, name: String)
          @DebugSnapshotIgnored
          case log((String) -> Void)
          @DebugSnapshotIgnored
          case _secret(SecretData)

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case increment
            case decrement(Bar.DebugSnapshot)
            case update(id: Int, name: String)
            case log
            case _secret
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .increment:
                return .increment
              case .decrement(let v1):
                return .decrement(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
              case .update(let v1, let v2):
                return .update(id: v1, name: v2)
              case .log:
                return .log
              case ._secret:
                return ._secret
              }
            }
          }

          public static func _debugSnapshot(_ value: FeatureAction, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .increment:
              return .increment
            case .decrement(let v1):
              return .decrement(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
            case .update(let v1, let v2):
              return .update(id: v1, name: v2)
            case .log:
              return .log
            case ._secret:
              return ._secret
            }
          }
        }

        extension FeatureAction: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func enumWithOptionalPayloadMapsAssociatedValue() {
      assertMacro {
        """
        @DebugSnapshot
        enum FeatureAction {
          @DebugSnapshotConvertible
          case decrement(Bar?)
          case increment
        }
        """
      } expansion: {
        """
        enum FeatureAction {
          @DebugSnapshotConvertible
          case decrement(Bar?)
          @DebugSnapshotTracked
          case increment

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case decrement(Bar.DebugSnapshot?)
            case increment
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .decrement(let v1):
                return .decrement(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
              case .increment:
                return .increment
              }
            }
          }

          public static func _debugSnapshot(_ value: FeatureAction, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .decrement(let v1):
              return .decrement(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
            case .increment:
              return .increment
            }
          }
        }

        extension FeatureAction: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func indirectEnumPropagatesToDebugSnapshotType() {
      assertMacro {
        """
        @DebugSnapshot
        indirect enum FeatureAction {
          @DebugSnapshotConvertible
          case next(FeatureAction)
          case done
        }
        """
      } expansion: {
        """
        indirect enum FeatureAction {
          @DebugSnapshotConvertible
          case next(FeatureAction)
          @DebugSnapshotTracked
          case done

          public indirect enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case next(FeatureAction.DebugSnapshot)
            case done
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .next(let v1):
                return .next(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
              case .done:
                return .done
              }
            }
          }

          public static func _debugSnapshot(_ value: FeatureAction, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .next(let v1):
              return .next(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
            case .done:
              return .done
            }
          }
        }

        extension FeatureAction: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func indirectCasePropagatesToDebugSnapshotCase() {
      assertMacro {
        """
        @DebugSnapshot
        enum FeatureAction {
          @DebugSnapshotConvertible
          indirect case next(FeatureAction)
          case done
        }
        """
      } expansion: {
        """
        enum FeatureAction {
          @DebugSnapshotConvertible
          indirect case next(FeatureAction)
          @DebugSnapshotTracked
          case done

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            indirect case next(FeatureAction.DebugSnapshot)
            case done
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .next(let v1):
                return .next(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
              case .done:
                return .done
              }
            }
          }

          public static func _debugSnapshot(_ value: FeatureAction, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .next(let v1):
              return .next(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
            case .done:
              return .done
            }
          }
        }

        extension FeatureAction: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func enumIgnoredCaseDropsPayloadFromSnapshot() {
      assertMacro {
        """
        @DebugSnapshot
        enum FeatureAction {
          @DebugSnapshotIgnored
          case decrement(Int, String)
          case increment
        }
        """
      } expansion: {
        """
        enum FeatureAction {
          @DebugSnapshotIgnored
          case decrement(Int, String)
          @DebugSnapshotTracked
          case increment

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case decrement
            case increment
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .decrement:
                return .decrement
              case .increment:
                return .increment
              }
            }
          }

          public static func _debugSnapshot(_ value: FeatureAction, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .decrement:
              return .decrement
            case .increment:
              return .increment
            }
          }
        }

        extension FeatureAction: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func enumConvertibleDefault() {
      assertMacro {
        """
        @DebugSnapshot
        enum Parent {
          @DebugSnapshotConvertible case child(Child = .make())
        }
        """
      } expansion: {
        """
        enum Parent {
          @DebugSnapshotConvertible case child(Child = .make())

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case child(Child.DebugSnapshot = DebugSnapshots.snap(.make() as Child))
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .child(let v1):
                return .child(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
              }
            }
          }

          public static func _debugSnapshot(_ value: Parent, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .child(let v1):
              return .child(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
            }
          }
        }

        extension Parent: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func enumConvertibleArray() {
      assertMacro {
        """
        @DebugSnapshot
        enum Parent {
          @DebugSnapshotConvertible case children([Child])
        }
        """
      } expansion: {
        """
        enum Parent {
          @DebugSnapshotConvertible case children([Child])

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case children([Child.DebugSnapshot])
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .children(let v1):
                return .children(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
              }
            }
          }

          public static func _debugSnapshot(_ value: Parent, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .children(let v1):
              return .children(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
            }
          }
        }

        extension Parent: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func enumConvertibleDictionary() {
      assertMacro {
        """
        @DebugSnapshot
        enum Parent {
          @DebugSnapshotConvertible case childrenByID([String: Child])
        }
        """
      } expansion: {
        """
        enum Parent {
          @DebugSnapshotConvertible case childrenByID([String: Child])

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case childrenByID([String: Child.DebugSnapshot])
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .childrenByID(let v1):
                return .childrenByID(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
              }
            }
          }

          public static func _debugSnapshot(_ value: Parent, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .childrenByID(let v1):
              return .childrenByID(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
            }
          }
        }

        extension Parent: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func enumConvertibleNoAssociatedValue() {
      assertMacro {
        """
        @DebugSnapshot
        enum Parent {
          @DebugSnapshotConvertible case empty
        }
        """
      } diagnostics: {
        """
        @DebugSnapshot
        enum Parent {
          @DebugSnapshotConvertible case empty
                                         ┬────
                                         ╰─ 🛑 Must be applied to a case with a single associated value
                                            ✏️ Remove '@DebugSnapshotConvertible'
        }
        """
      } fixes: {
        """
        @DebugSnapshot
        enum Parent {
          case empty
        }
        """
      } expansion: {
        """
        enum Parent {
          @DebugSnapshotTracked
          case empty

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case empty
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .empty:
                return .empty
              }
            }
          }

          public static func _debugSnapshot(_ value: Parent, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .empty:
              return .empty
            }
          }
        }

        extension Parent: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func enumConvertibleMultipleAssociatedValues() {
      assertMacro {
        """
        @DebugSnapshot
        enum Parent {
          @DebugSnapshotConvertible case pair(Child, Child)
        }
        """
      } diagnostics: {
        """
        @DebugSnapshot
        enum Parent {
          @DebugSnapshotConvertible case pair(Child, Child)
                                         ┬─────────────────
                                         ╰─ 🛑 Must be applied to a case with a single associated value
                                            ✏️ Remove '@DebugSnapshotConvertible'
        }
        """
      } fixes: {
        """
        @DebugSnapshot
        enum Parent {
          case pair(Child, Child)
        }
        """
      } expansion: {
        """
        enum Parent {
          @DebugSnapshotTracked
          case pair(Child, Child)

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case pair(Child, Child)
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .pair(let v1, let v2):
                return .pair(v1, v2)
              }
            }
          }

          public static func _debugSnapshot(_ value: Parent, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .pair(let v1, let v2):
              return .pair(v1, v2)
            }
          }
        }

        extension Parent: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func enumConvertibleDefaultRewritesSelf() {
      assertMacro {
        """
        @DebugSnapshot
        enum Parent {
          @DebugSnapshotConvertible case child(Child = Self.makeChild())
          static func makeChild() -> Child { Child() }
        }
        """
      } expansion: {
        """
        enum Parent {
          @DebugSnapshotConvertible case child(Child = Self.makeChild())
          static func makeChild() -> Child { Child() }

          public enum DebugSnapshot: DebugSnapshots.DebugSnapshotConvertible {
            case child(Child.DebugSnapshot = DebugSnapshots.snap(Parent.makeChild() as Child))
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              switch value {
              case .child(let v1):
                return .child(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
              }
            }
          }

          public static func _debugSnapshot(_ value: Parent, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            switch value {
            case .child(let v1):
              return .child(DebugSnapshots._debugSnapshot(v1, visitor: &visitor))
            }
          }
        }

        extension Parent: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func missingTypeAnnotation() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @FetchAll(Reminder.all) var reminders
        }
        """
      } expansion: {
        #"""
        final class FeatureModel {
          @FetchAll(Reminder.all)
          @DebugSnapshotTracked var reminders

          public struct DebugSnapshotValue {
            public var reminders: _$DebugSnapshotWitness.reminders
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(reminders: _$DebugSnapshotWitness.reminders) {
              self._snapshot = DebugSnapshotValue(reminders: reminders)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(reminders: value.reminders)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(reminders: value.reminders)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }

          public protocol _$DebugSnapshotTypes {
            associatedtype reminders
            static var remindersType: reminders.Type {
              get
            }
          }

          public enum _$DebugSnapshotWitness: _$DebugSnapshotTypes {
            public static let remindersType = DebugSnapshots._memberType(\FeatureModel.reminders)
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }

    @Test func structWithOptionalConvertibleAddsIndirection() {
      assertMacro {
        """
        @DebugSnapshot
        struct State {
          @DebugSnapshotConvertible var nested: State?
          var count: Int = 0
        }
        """
      } expansion: {
        """
        struct State {
          @DebugSnapshotConvertible var nested: State?
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int = 0

          public struct DebugSnapshot: CustomReflectable, DebugSnapshots.DebugSnapshotConvertible {
            @DebugSnapshots._Snap public var nested = DebugSnapshots._snapshotDefault(nil as State?)
            @DebugSnapshots._Snap public var count = DebugSnapshots._snapshotDefault(0 as Int)
            public var customMirror: Mirror {
              Mirror(self, children: ["nested": nested as Any, "count": count as Any], displayStyle: .struct)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              var snapshot = value
              snapshot.nested = DebugSnapshots._debugSnapshot(value.nested, visitor: &visitor)
              snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: State, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            var snapshot = DebugSnapshot()
            snapshot.nested = DebugSnapshots._debugSnapshot(value.nested, visitor: &visitor)
            snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
            return snapshot
          }
        }

        extension State: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func structWithNonOptionalConvertibleAddsIndirection() {
      assertMacro {
        """
        @DebugSnapshot
        struct State {
          @DebugSnapshotConvertible var child: Child
          var count: Int = 0
        }
        """
      } expansion: {
        """
        struct State {
          @DebugSnapshotConvertible var child: Child
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Int).self)
          var count: Int = 0

          public struct DebugSnapshot: CustomReflectable, DebugSnapshots.DebugSnapshotConvertible {
            @DebugSnapshots._Snap public var child = DebugSnapshots._snapshotType((Child).self)
            @DebugSnapshots._Snap public var count = DebugSnapshots._snapshotDefault(0 as Int)
            public var customMirror: Mirror {
              Mirror(self, children: ["child": child as Any, "count": count as Any], displayStyle: .struct)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              var snapshot = value
              snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
              snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: State, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            var snapshot = DebugSnapshot()
            snapshot.child = DebugSnapshots._debugSnapshot(value.child, visitor: &visitor)
            snapshot.count = DebugSnapshots._debugSnapshot(value.count, visitor: &visitor)
            return snapshot
          }
        }

        extension State: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func literals() {
      assertMacro {
        """
        @DebugSnapshot
        final class State {
          var count = 0
          var opacity = 0.5
          var text = ""
        }
        """
      } expansion: {
        """
        final class State {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: 0))
          var count = 0
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: 0.5))
          var opacity = 0.5
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: ""))
          var text = ""

          public struct DebugSnapshotValue {
            public var count = 0
            public var opacity = 0.5
            public var text = ""
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int = 0, opacity: Double = 0.5, text: String = "") {
              self._snapshot = DebugSnapshotValue(count: count, opacity: opacity, text: text)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count, opacity: value.opacity, text: value.text)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: State, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count, opacity: value.opacity, text: value.text)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension State: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func nilDefault() {
      assertMacro {
        """
        @DebugSnapshot
        final class State {
          var child: Child?
        }
        """
      } expansion: {
        """
        final class State {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((Child?).self)
          var child: Child?

          public struct DebugSnapshotValue {
            public var child: Child?
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: Child? = nil) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(child: value.child)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: State, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(child: value.child)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension State: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func actorDiagnostic() {
      assertMacro {
        """
        @DebugSnapshot
        final actor FeatureModel {
          var count: Int = 0
        }
        """
      } diagnostics: {
        """
        @DebugSnapshot
        ╰─ 🛑 '@DebugSnapshot' can only be applied to classes, structs, and enums
        final actor FeatureModel {
          var count: Int = 0
        }
        """
      }
    }

    @Test func logChanges() {
      assertMacro {
        """
        @DebugSnapshot(.logChanges)
        class FeatureModel {
          var count = 0
          func incrementButtonTapped() {
            count += 1
          }
        }
        """
      } expansion: {
        #"""
        class FeatureModel {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: 0))
          var count = 0
          @LogChanges
          func incrementButtonTapped() {
            count += 1
          }

          public struct DebugSnapshotValue {
            public var count = 0
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int = 0) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }

          public static var _logChanges: Set<AnyKeyPath> {
            [\FeatureModel.count]
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }

    @Test func withoutTypeAnnotation() {
      assertMacro {
        """
        @DebugSnapshot
        class FeatureModel {
          var child = Child()
        }
        """
      } expansion: {
        #"""
        class FeatureModel {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: Child()))
          var child = Child()

          public struct DebugSnapshotValue {
            public var child: _$DebugSnapshotWitness.child = Child()
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(child: _$DebugSnapshotWitness.child = Child()) {
              self._snapshot = DebugSnapshotValue(child: child)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(child: value.child)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(child: value.child)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }

          public protocol _$DebugSnapshotTypes {
            associatedtype child
            static var childType: child.Type {
              get
            }
          }

          public enum _$DebugSnapshotWitness: _$DebugSnapshotTypes {
            public static let childType = DebugSnapshots._memberType(\FeatureModel.child)
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }

    @Test func structWithoutTypeAnnotation() {
      assertMacro {
        """
        @DebugSnapshot
        struct Feature {
          @FetchAll(Reminder.all) var reminders
        }
        """
      } expansion: {
        #"""
        struct Feature {
          @FetchAll(Reminder.all)
          @DebugSnapshotTracked var reminders

          public struct DebugSnapshot: CustomReflectable, DebugSnapshots.DebugSnapshotConvertible {
            @DebugSnapshots._Snap public var reminders = DebugSnapshots._snapshotType((_$DebugSnapshotWitness.reminders).self)
            public var customMirror: Mirror {
              Mirror(self, children: ["reminders": reminders as Any], displayStyle: .struct)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              var snapshot = value
              snapshot.reminders = DebugSnapshots._debugSnapshot(value.reminders, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: Feature, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            var snapshot = DebugSnapshot()
            snapshot.reminders = DebugSnapshots._debugSnapshot(value.reminders, visitor: &visitor)
            return snapshot
          }

          public protocol _$DebugSnapshotTypes {
            associatedtype reminders
            static var remindersType: reminders.Type {
              get
            }
          }

          public enum _$DebugSnapshotWitness: _$DebugSnapshotTypes {
            public static let remindersType = DebugSnapshots._memberType(\Feature.reminders)
          }
        }

        extension Feature: DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }

    @Test func mainActorWithoutTypeAnnotation() {
      assertMacro {
        """
        @DebugSnapshot
        @MainActor
        final class FeatureModel {
          @FetchAll(Reminder.all) var reminders
          var count = Count()
        }
        """
      } expansion: {
        #"""
        @MainActor
        final class FeatureModel {
          @FetchAll(Reminder.all)
          @DebugSnapshotTracked var reminders
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: Count()))
          var count = Count()

          public struct DebugSnapshotValue {
            public var reminders: _$DebugSnapshotWitness.reminders
            public var count: _$DebugSnapshotWitness.count = Count()
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(reminders: _$DebugSnapshotWitness.reminders, count: _$DebugSnapshotWitness.count = Count()) {
              self._snapshot = DebugSnapshotValue(reminders: reminders, count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(reminders: value.reminders, count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(reminders: value.reminders, count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }

          @MainActor public protocol _$DebugSnapshotTypes {
            associatedtype reminders
            static var remindersType: reminders.Type {
              get
            }
            associatedtype count
            static var countType: count.Type {
              get
            }
          }

          public enum _$DebugSnapshotWitness: _$DebugSnapshotTypes {
            @MainActor public static let remindersType = DebugSnapshots._memberType(\FeatureModel.reminders)
            @MainActor public static let countType = DebugSnapshots._memberType(\FeatureModel.count)
          }
        }

        extension FeatureModel: @MainActor DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }

    @Test func convertibleWithoutTypeAnnotation() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotConvertible var children = [ChildModel]()
        }
        """
      } expansion: {
        #"""
        final class FeatureModel {
          @DebugSnapshotConvertible var children = [ChildModel]()

          public struct DebugSnapshotValue {
            public var children: _$DebugSnapshotWitness.children.DebugSnapshot = DebugSnapshots.snap([ChildModel]() as _$DebugSnapshotWitness.children)
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(children: _$DebugSnapshotWitness.children.DebugSnapshot = DebugSnapshots.snap([ChildModel]() as _$DebugSnapshotWitness.children)) {
              self._snapshot = DebugSnapshotValue(children: children)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              snapshot.children = DebugSnapshots._debugSnapshot(value.children, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            snapshot.children = DebugSnapshots._debugSnapshot(value.children, visitor: &visitor)
            return snapshot
          }

          public protocol _$DebugSnapshotTypes {
            associatedtype children
            static var childrenType: children.Type {
              get
            }
          }

          public enum _$DebugSnapshotWitness: _$DebugSnapshotTypes {
            public static let childrenType = DebugSnapshots._memberType(\FeatureModel.children)
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }

    @Test func genericWithoutTypeAnnotation() {
      assertMacro {
        """
        @DebugSnapshot
        final class FeatureModel<Value> {
          var count = Count()
        }
        """
      } diagnostics: {
        """
        @DebugSnapshot
        final class FeatureModel<Value> {
          var count = Count()
              ┬──────────────
              ╰─ 🛑 Missing required type annotation
                 ✏️ Insert ': <#Type#>'
        }
        """
      } fixes: {
        """
        @DebugSnapshot
        final class FeatureModel<Value> {
          var count: <#Type#> = Count()
        }
        """
      } expansion: {
        """
        final class FeatureModel<Value> {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((<#Type#>).self)
          var count: <#Type#> = Count()

          public struct DebugSnapshotValue {
            public var count: <#Type#> = Count()
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: <#Type#> = Count()) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func genericContextWithoutTypeAnnotation() {
      assertMacro {
        """
        enum Container<Value> {
          @DebugSnapshot
          final class FeatureModel<Value> {
            var count = Count()
          }
        }
        """
      } diagnostics: {
        """
        enum Container<Value> {
          @DebugSnapshot
          final class FeatureModel<Value> {
            var count = Count()
                ┬──────────────
                ╰─ 🛑 Missing required type annotation
                   ✏️ Insert ': <#Type#>'
          }
        }
        """
      } fixes: {
        """
        enum Container<Value> {
          @DebugSnapshot
          final class FeatureModel<Value> {
            var count: <#Type#> = Count()
          }
        }
        """
      } expansion: {
        """
        enum Container<Value> {
          final class FeatureModel<Value> {
            @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck((<#Type#>).self)
            var count: <#Type#> = Count()

            public struct DebugSnapshotValue {
              public var count: <#Type#> = Count()
            }

            public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
              public var _snapshot: DebugSnapshotValue
              public var _originIdentifier: ObjectIdentifier?
              public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
              public init(count: <#Type#> = Count()) {
                self._snapshot = DebugSnapshotValue(count: count)
              }
              public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
                if let existing: DebugSnapshot = visitor.lookup(value) {
                  return existing
                }
                let snapshot = DebugSnapshot(count: value.count)
                snapshot._originIdentifier = value._originIdentifier
                visitor.register(value, snapshot: snapshot)
                return snapshot
              }
            }

            public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = ObjectIdentifier(value)
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }
        }

        extension Container.FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func ignoredWithoutTypeAnnotation() {
      assertMacro {
        """
        @DebugSnapshot
        class FeatureModel {
          @DebugSnapshotIgnored var child = Child()
        }
        """
      } expansion: {
        """
        class FeatureModel {
          @DebugSnapshotIgnored var child = Child()

          public struct DebugSnapshotValue {

          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init() {
              self._snapshot = DebugSnapshotValue()
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func dependencyPropertyWrapperIgnored() {
      assertMacro {
        #"""
        @DebugSnapshot
        final class FeatureModel {
          @Dependency(\.uuid) var uuid
          var count = 0
        }
        """#
      } expansion: {
        #"""
        final class FeatureModel {
          @Dependency(\.uuid)
          @DebugSnapshotIgnored var uuid
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: 0))
          var count = 0

          public struct DebugSnapshotValue {
            public var count = 0
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int = 0) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }

    @Test func dependencyPropertyWrapperTrackedOverride() {
      assertMacro {
        #"""
        @DebugSnapshot
        final class FeatureModel {
          @DebugSnapshotTracked @Dependency(\.uuid) var uuid: UUIDGenerator
          var count = 0
        }
        """#
      } expansion: {
        #"""
        final class FeatureModel {
          @DebugSnapshotTracked @Dependency(\.uuid) var uuid: UUIDGenerator
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: 0))
          var count = 0

          public struct DebugSnapshotValue {
            public var uuid: UUIDGenerator
            public var count = 0
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(uuid: UUIDGenerator, count: Int = 0) {
              self._snapshot = DebugSnapshotValue(uuid: uuid, count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(uuid: value.uuid, count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(uuid: value.uuid, count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }

    @Test func negativeLiteralDefault() {
      assertMacro {
        """
        @DebugSnapshot
        class FeatureModel {
          var count = -1
          var ratio = -2.5
        }
        """
      } expansion: {
        """
        class FeatureModel {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: -1))
          var count = -1
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: -2.5))
          var ratio = -2.5

          public struct DebugSnapshotValue {
            public var count = -1
            public var ratio = -2.5
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int = -1, ratio: Double = -2.5) {
              self._snapshot = DebugSnapshotValue(count: count, ratio: ratio)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count, ratio: value.ratio)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count, ratio: value.ratio)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func `allow @LogChanges on nonisolated methods of non-@MainActor`() {
      assertMacro {
        """
        @DebugSnapshot(.logChanges)
        class FeatureModel {
          nonisolated func noop() {}
        }
        """
      } expansion: {
        """
        class FeatureModel {
          @LogChanges
          nonisolated func noop() {}

          public struct DebugSnapshotValue {

          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init() {
              self._snapshot = DebugSnapshotValue()
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }

          public static var _logChanges: Set<AnyKeyPath> {
            []
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func `do not apply @LogChanges to nonisolated methods of main actors`() {
      assertMacro {
        """
        @MainActor
        @DebugSnapshot(.logChanges)
        class FeatureModel {
          nonisolated func noop() {}
        }
        """
      } expansion: {
        """
        @MainActor
        class FeatureModel {
          @LogChangesIgnored
          nonisolated func noop() {}

          public struct DebugSnapshotValue {

          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init() {
              self._snapshot = DebugSnapshotValue()
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot()
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot()
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }

          public static var _logChanges: Set<AnyKeyPath> {
            []
          }
        }

        extension FeatureModel: @MainActor DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func fileprivateSet() {
      assertMacro {
        """
        @DebugSnapshot
        class FeatureModel {
          fileprivate(set) var count = 0
        }
        """
      } expansion: {
        """
        class FeatureModel {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: 0))
          fileprivate(set) var count = 0

          public struct DebugSnapshotValue {
            public var count = 0
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            public init(count: Int = 0) {
              self._snapshot = DebugSnapshotValue(count: count)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(count: value.count)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: FeatureModel, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(count: value.count)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }
        }

        extension FeatureModel: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func publicHidesInternal() {
      assertMacro {
        """
        @DebugSnapshot
        public struct Foo {
          public var bar = ""
          var baz = 0
          @DebugSnapshotTracked
          var qux = 1
        }
        """
      } expansion: {
        """
        public struct Foo {
          @DebugSnapshotTracked @DebugSnapshots.DebugSnapshotCheck(Swift.type(of: ""))
          public var bar = ""
          @DebugSnapshotIgnored
          var baz = 0
          @DebugSnapshotTracked
          var qux = 1

          public struct DebugSnapshot: CustomReflectable, DebugSnapshots.DebugSnapshotConvertible {
            @DebugSnapshots._Snap public var bar = DebugSnapshots._snapshotDefault("")
            @DebugSnapshots._Snap internal var qux = DebugSnapshots._snapshotDefault(1)
            public var customMirror: Mirror {
              Mirror(self, children: ["bar": bar as Any, "qux": qux as Any], displayStyle: .struct)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              var snapshot = value
              snapshot.bar = DebugSnapshots._debugSnapshot(value.bar, visitor: &visitor)
              snapshot.qux = DebugSnapshots._debugSnapshot(value.qux, visitor: &visitor)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: Foo, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            var snapshot = DebugSnapshot()
            snapshot.bar = DebugSnapshots._debugSnapshot(value.bar, visitor: &visitor)
            snapshot.qux = DebugSnapshots._debugSnapshot(value.qux, visitor: &visitor)
            return snapshot
          }
        }

        extension Foo: DebugSnapshots.DebugSnapshotConvertible {
        }
        """
      }
    }

    @Test func internalTrackedPropertyUsesInternalTypeWitness() {
      assertMacro {
        """
        @DebugSnapshot
        public final class Foo {
          @DebugSnapshotTracked
          var bar = Bar()
        }
        """
      } expansion: {
        #"""
        public final class Foo {
          @DebugSnapshotTracked
          var bar = Bar()

          public struct DebugSnapshotValue {
            internal var bar: _$DebugSnapshotWitness.Internal.bar = Bar()
          }

          public final class DebugSnapshot: DebugSnapshots._DebugSnapshotObject, DebugSnapshots.DebugSnapshotConvertible {
            public var _snapshot: DebugSnapshotValue
            public var _originIdentifier: ObjectIdentifier?
            public var _diffSnapshot: (any DebugSnapshots._DebugSnapshotObject)?
            internal init(bar: _$DebugSnapshotWitness.Internal.bar = Bar()) {
              self._snapshot = DebugSnapshotValue(bar: bar)
            }
            public static func _debugSnapshot(_ value: DebugSnapshot, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
              if let existing: DebugSnapshot = visitor.lookup(value) {
                return existing
              }
              let snapshot = DebugSnapshot(bar: value.bar)
              snapshot._originIdentifier = value._originIdentifier
              visitor.register(value, snapshot: snapshot)
              return snapshot
            }
          }

          public static func _debugSnapshot(_ value: Foo, visitor: inout DebugSnapshots._DebugSnapshotVisitor) -> DebugSnapshot {
            if let existing: DebugSnapshot = visitor.lookup(value) {
              return existing
            }
            let snapshot = DebugSnapshot(bar: value.bar)
            snapshot._originIdentifier = ObjectIdentifier(value)
            visitor.register(value, snapshot: snapshot)
            return snapshot
          }

          public enum _$DebugSnapshotWitness {
            internal protocol InternalTypes {
              associatedtype bar
              static var barType: bar.Type {
                get
              }
            }
            internal enum Internal: InternalTypes {
              internal static let barType = DebugSnapshots._memberType(\Foo.bar)
            }
          }
        }

        extension Foo: DebugSnapshots.DebugSnapshotConvertible {
        }
        """#
      }
    }
  }
#endif

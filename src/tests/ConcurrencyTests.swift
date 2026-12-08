import Dflat
import FlatBuffers
import Foundation
import SQLiteDflat
import XCTest

class ConcurrencyTests: XCTestCase {
  var filePath: String?
  var dflat: Workspace?

  override func setUp() {
    let filePath = NSTemporaryDirectory().appending("\(UUID().uuidString).db")
    self.filePath = filePath
    dflat = SQLiteWorkspace(filePath: filePath, fileProtectionLevel: .noProtection)
  }

  override func tearDown() {
    dflat?.shutdown()
  }

  func testConcurrentUpdatesAAB() {
    guard let dflat = dflat else { return }
    let update1 = XCTestExpectation(description: "transcation 1")
    dflat.performChanges(
      [MyGame.Sample.Monster.self],
      changesHandler: { txnContext in
        let creationRequest1 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest1.name = "name1"
        creationRequest1.mana = 100
        creationRequest1.color = .green
        try! txnContext.submit(creationRequest1)
        let creationRequest2 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest2.name = "name2"
        creationRequest2.mana = 50
        creationRequest2.color = .green
        try! txnContext.submit(creationRequest2)
        let creationRequest3 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest3.name = "name3"
        creationRequest3.mana = 20
        creationRequest3.color = .green
        try! txnContext.submit(creationRequest3)
        let creationRequest4 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest4.name = "name4"
        creationRequest4.mana = 120
        creationRequest4.color = .green
        try! txnContext.submit(creationRequest4)
      }
    ) { success in
      update1.fulfill()
    }
    let update2 = XCTestExpectation(description: "transcation 2")
    dflat.performChanges(
      [MyGame.SampleV2.Monster.self],
      changesHandler: { txnContext in
        let creationRequest1 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest1.name = "name1"
        creationRequest1.mana = 100
        creationRequest1.color = .green
        try! txnContext.submit(creationRequest1)
        let creationRequest2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest2.name = "name2"
        creationRequest2.mana = 50
        creationRequest2.color = .green
        try! txnContext.submit(creationRequest2)
        let creationRequest3 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest3.name = "name3"
        creationRequest3.mana = 20
        creationRequest3.color = .green
        try! txnContext.submit(creationRequest3)
        let creationRequest4 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest4.name = "name4"
        creationRequest4.mana = 120
        creationRequest4.color = .green
        try! txnContext.submit(creationRequest4)
      }
    ) { success in
      update2.fulfill()
    }
    let update3 = XCTestExpectation(description: "transcation 3")
    dflat.performChanges(
      [MyGame.Sample.Monster.self, MyGame.SampleV2.Monster.self],
      changesHandler: { txnContext in
        // At this point, we should be able to see all
        let fetchedResult1 = dflat.fetch(for: MyGame.Sample.Monster.self).all()
        XCTAssert(fetchedResult1.count == 4)
        let fetchedResult2 = dflat.fetch(for: MyGame.SampleV2.Monster.self).all()
        XCTAssert(fetchedResult2.count == 4)
        let deleteObj1 = MyGame.SampleV2.Monster(name: "name1", color: .green)
        let deletionRequest1 = MyGame.SampleV2.MonsterChangeRequest.deletionRequest(deleteObj1)
        try! txnContext.submit(deletionRequest1!)
        let deleteObj2 = MyGame.Sample.Monster(name: "name2", color: .green)
        let deletionRequest2 = MyGame.Sample.MonsterChangeRequest.deletionRequest(deleteObj2)
        try! txnContext.submit(deletionRequest2!)
      }
    ) { success in
      update3.fulfill()
    }
    wait(for: [update1, update2, update3], timeout: 10.0)
    let fetchedResult1 = dflat.fetch(for: MyGame.Sample.Monster.self).all()
    XCTAssert(fetchedResult1.count == 3)
    XCTAssertEqual(fetchedResult1[0].name, "name1")
    XCTAssertEqual(fetchedResult1[1].name, "name3")
    XCTAssertEqual(fetchedResult1[2].name, "name4")
    let fetchedResult2 = dflat.fetch(for: MyGame.SampleV2.Monster.self).all()
    XCTAssert(fetchedResult2.count == 3)
    XCTAssertEqual(fetchedResult2[0].name, "name2")
    XCTAssertEqual(fetchedResult2[1].name, "name3")
    XCTAssertEqual(fetchedResult2[2].name, "name4")
  }

  func testConcurrentUpdatesABB() {
    guard let dflat = dflat else { return }
    let update3 = XCTestExpectation(description: "transcation 3")
    dflat.performChanges(
      [MyGame.Sample.Monster.self, MyGame.SampleV2.Monster.self],
      changesHandler: { txnContext in
        let creationRequest1 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest1.name = "name1"
        creationRequest1.mana = 100
        creationRequest1.color = .green
        try! txnContext.submit(creationRequest1)
        let creationRequest2 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest2.name = "name2"
        creationRequest2.mana = 50
        creationRequest2.color = .green
        try! txnContext.submit(creationRequest2)
        let creationRequest3 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest3.name = "name3"
        creationRequest3.mana = 20
        creationRequest3.color = .green
        try! txnContext.submit(creationRequest3)
        let creationRequest4 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest4.name = "name4"
        creationRequest4.mana = 120
        creationRequest4.color = .green
        try! txnContext.submit(creationRequest4)
        let creationRequest1v2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest1v2.name = "name1"
        creationRequest1v2.mana = 100
        creationRequest1v2.color = .green
        try! txnContext.submit(creationRequest1v2)
        let creationRequest2v2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest2v2.name = "name2"
        creationRequest2v2.mana = 50
        creationRequest2v2.color = .green
        try! txnContext.submit(creationRequest2v2)
        let creationRequest3v2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest3v2.name = "name3"
        creationRequest3v2.mana = 20
        creationRequest3v2.color = .green
        try! txnContext.submit(creationRequest3v2)
        let creationRequest4v2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest4v2.name = "name4"
        creationRequest4v2.mana = 120
        creationRequest4v2.color = .green
        try! txnContext.submit(creationRequest4v2)
      }
    ) { success in
      update3.fulfill()
    }
    let update1 = XCTestExpectation(description: "transcation 1")
    dflat.performChanges(
      [MyGame.Sample.Monster.self],
      changesHandler: { txnContext in
        // At this point, we should be able to see all
        let fetchedResult1 = dflat.fetch(for: MyGame.Sample.Monster.self).all()
        XCTAssert(fetchedResult1.count == 4)
        let deleteObj2 = MyGame.Sample.Monster(name: "name2", color: .green)
        let deletionRequest2 = MyGame.Sample.MonsterChangeRequest.deletionRequest(deleteObj2)
        try! txnContext.submit(deletionRequest2!)
      }
    ) { success in
      update1.fulfill()
    }
    let update2 = XCTestExpectation(description: "transcation 2")
    dflat.performChanges(
      [MyGame.SampleV2.Monster.self],
      changesHandler: { txnContext in
        let fetchedResult2 = dflat.fetch(for: MyGame.SampleV2.Monster.self).all()
        XCTAssert(fetchedResult2.count == 4)
        let deleteObj1 = MyGame.SampleV2.Monster(name: "name1", color: .green)
        let deletionRequest1 = MyGame.SampleV2.MonsterChangeRequest.deletionRequest(deleteObj1)
        try! txnContext.submit(deletionRequest1!)
      }
    ) { success in
      update2.fulfill()
    }
    wait(for: [update1, update2, update3], timeout: 10.0)
    let fetchedResult1 = dflat.fetch(for: MyGame.Sample.Monster.self).all()
    XCTAssert(fetchedResult1.count == 3)
    XCTAssertEqual(fetchedResult1[0].name, "name1")
    XCTAssertEqual(fetchedResult1[1].name, "name3")
    XCTAssertEqual(fetchedResult1[2].name, "name4")
    let fetchedResult2 = dflat.fetch(for: MyGame.SampleV2.Monster.self).all()
    XCTAssert(fetchedResult2.count == 3)
    XCTAssertEqual(fetchedResult2[0].name, "name2")
    XCTAssertEqual(fetchedResult2[1].name, "name3")
    XCTAssertEqual(fetchedResult2[2].name, "name4")
  }

  func testConcurrentUpdatesABBAB() {
    guard let dflat = dflat else { return }
    let update3 = XCTestExpectation(description: "transcation 3")
    dflat.performChanges(
      [MyGame.Sample.Monster.self, MyGame.SampleV2.Monster.self],
      changesHandler: { txnContext in
        let creationRequest1 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest1.name = "name1"
        creationRequest1.mana = 100
        creationRequest1.color = .green
        try! txnContext.submit(creationRequest1)
        let creationRequest2 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest2.name = "name2"
        creationRequest2.mana = 50
        creationRequest2.color = .green
        try! txnContext.submit(creationRequest2)
        let creationRequest3 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest3.name = "name3"
        creationRequest3.mana = 20
        creationRequest3.color = .green
        try! txnContext.submit(creationRequest3)
        let creationRequest4 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest4.name = "name4"
        creationRequest4.mana = 120
        creationRequest4.color = .green
        try! txnContext.submit(creationRequest4)
        let creationRequest1v2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest1v2.name = "name1"
        creationRequest1v2.mana = 100
        creationRequest1v2.color = .green
        try! txnContext.submit(creationRequest1v2)
        let creationRequest2v2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest2v2.name = "name2"
        creationRequest2v2.mana = 50
        creationRequest2v2.color = .green
        try! txnContext.submit(creationRequest2v2)
        let creationRequest3v2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest3v2.name = "name3"
        creationRequest3v2.mana = 20
        creationRequest3v2.color = .green
        try! txnContext.submit(creationRequest3v2)
        let creationRequest4v2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest4v2.name = "name4"
        creationRequest4v2.mana = 120
        creationRequest4v2.color = .green
        try! txnContext.submit(creationRequest4v2)
      }
    ) { success in
      update3.fulfill()
    }
    let update1 = XCTestExpectation(description: "transcation 1")
    dflat.performChanges(
      [MyGame.Sample.Monster.self],
      changesHandler: { txnContext in
        // At this point, we should be able to see all
        let fetchedResult1 = dflat.fetch(for: MyGame.Sample.Monster.self).all()
        XCTAssert(fetchedResult1.count == 4)
        let updateObj2 = MyGame.Sample.Monster(name: "name2", color: .green)
        let changeRequest2 = MyGame.Sample.MonsterChangeRequest.changeRequest(updateObj2)!
        changeRequest2.mana = 25
        try! txnContext.submit(changeRequest2)
      }
    ) { success in
      update1.fulfill()
    }
    let update2 = XCTestExpectation(description: "transcation 2")
    dflat.performChanges(
      [MyGame.SampleV2.Monster.self],
      changesHandler: { txnContext in
        let fetchedResult2 = dflat.fetch(for: MyGame.SampleV2.Monster.self).all()
        XCTAssert(fetchedResult2.count == 4)
        let updateObj1 = MyGame.SampleV2.Monster(name: "name1", color: .green)
        let changeRequest1 = MyGame.SampleV2.MonsterChangeRequest.changeRequest(updateObj1)!
        changeRequest1.mana = 75
        try! txnContext.submit(changeRequest1)
      }
    ) { success in
      update2.fulfill()
    }
    let update4 = XCTestExpectation(description: "transcation 4")
    dflat.performChanges(
      [MyGame.Sample.Monster.self, MyGame.SampleV2.Monster.self],
      changesHandler: { txnContext in
        // At this point, we should be able to see all
        let fetchedResult1 = dflat.fetch(for: MyGame.Sample.Monster.self).all()
        XCTAssert(fetchedResult1.count == 4)
        let deleteObj2 = MyGame.Sample.Monster(name: "name2", color: .green)
        let deletionRequest2 = MyGame.Sample.MonsterChangeRequest.deletionRequest(deleteObj2)
        try! txnContext.submit(deletionRequest2!)
        let fetchedResult2 = dflat.fetch(for: MyGame.SampleV2.Monster.self).all()
        XCTAssert(fetchedResult2.count == 4)
        let deleteObj1 = MyGame.SampleV2.Monster(name: "name1", color: .green)
        let deletionRequest1 = MyGame.SampleV2.MonsterChangeRequest.deletionRequest(deleteObj1)
        try! txnContext.submit(deletionRequest1!)
      }
    ) { success in
      update4.fulfill()
    }
    wait(for: [update1, update2, update3, update4], timeout: 10.0)
    let fetchedResult1 = dflat.fetch(for: MyGame.Sample.Monster.self).all()
    XCTAssert(fetchedResult1.count == 3)
    XCTAssertEqual(fetchedResult1[0].name, "name1")
    XCTAssertEqual(fetchedResult1[1].name, "name3")
    XCTAssertEqual(fetchedResult1[2].name, "name4")
    let fetchedResult2 = dflat.fetch(for: MyGame.SampleV2.Monster.self).all()
    XCTAssert(fetchedResult2.count == 3)
    XCTAssertEqual(fetchedResult2[0].name, "name2")
    XCTAssertEqual(fetchedResult2[1].name, "name3")
    XCTAssertEqual(fetchedResult2[2].name, "name4")
  }

  func testSQLiteWriteLock() {
    guard let dflat = dflat else { return }
    let update1 = XCTestExpectation(description: "transcation 1")
    dflat.performChanges(
      [MyGame.Sample.Monster.self],
      changesHandler: { txnContext in
        let creationRequest1 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest1.name = "name1"
        creationRequest1.mana = 100
        creationRequest1.color = .green
        try! txnContext.submit(creationRequest1)
        let creationRequest2 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest2.name = "name2"
        creationRequest2.mana = 50
        creationRequest2.color = .green
        try! txnContext.submit(creationRequest2)
        let creationRequest3 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest3.name = "name3"
        creationRequest3.mana = 20
        creationRequest3.color = .green
        try! txnContext.submit(creationRequest3)
        let creationRequest4 = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest4.name = "name4"
        creationRequest4.mana = 120
        creationRequest4.color = .green
        try! txnContext.submit(creationRequest4)
      }
    ) { success in
      update1.fulfill()
    }
    wait(for: [update1], timeout: 10.0)
    let update2 = XCTestExpectation(description: "transcation 2")
    dflat.performChanges(
      [MyGame.SampleV2.Monster.self],
      changesHandler: { txnContext in
        let creationRequest1 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest1.name = "name1"
        creationRequest1.mana = 100
        creationRequest1.color = .green
        try! txnContext.submit(creationRequest1)
        let creationRequest2 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest2.name = "name2"
        creationRequest2.mana = 50
        creationRequest2.color = .green
        try! txnContext.submit(creationRequest2)
        let creationRequest3 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest3.name = "name3"
        creationRequest3.mana = 20
        creationRequest3.color = .green
        try! txnContext.submit(creationRequest3)
        let creationRequest4 = MyGame.SampleV2.MonsterChangeRequest.creationRequest()
        creationRequest4.name = "name4"
        creationRequest4.mana = 120
        creationRequest4.color = .green
        try! txnContext.submit(creationRequest4)
      }
    ) { success in
      update2.fulfill()
    }
    wait(for: [update2], timeout: 10.0)
    let group = DispatchGroup()
    group.enter()
    group.enter()
    let update3 = XCTestExpectation(description: "transcation 3")
    dflat.performChanges(
      [MyGame.Sample.Monster.self],
      changesHandler: { txnContext in
        let o1 = MyGame.Sample.Monster(name: "name1", color: .green)
        let o2 = MyGame.Sample.Monster(name: "name2", color: .green)
        if let changeRequest1 = MyGame.Sample.MonsterChangeRequest.changeRequest(o1) {
          changeRequest1.mana = 10
          if let changeRequest2 = MyGame.Sample.MonsterChangeRequest.changeRequest(o2) {
            changeRequest2.mana = 20
            group.leave()
            group.wait()
            try! txnContext.submit(changeRequest1)
            try! txnContext.submit(changeRequest2)
          }
        }
      }
    ) { success in
      update3.fulfill()
    }
    let update4 = XCTestExpectation(description: "transcation 4")
    dflat.performChanges(
      [MyGame.SampleV2.Monster.self],
      changesHandler: { txnContext in
        let o1 = MyGame.SampleV2.Monster(name: "name1", color: .green)
        let o2 = MyGame.SampleV2.Monster(name: "name2", color: .green)
        if let changeRequest1 = MyGame.SampleV2.MonsterChangeRequest.changeRequest(o1) {
          changeRequest1.mana = 10
          if let changeRequest2 = MyGame.SampleV2.MonsterChangeRequest.changeRequest(o2) {
            changeRequest2.mana = 20
            group.leave()
            group.wait()
            try! txnContext.submit(changeRequest1)
            try! txnContext.submit(changeRequest2)
          }
        }
      }
    ) { success in
      update4.fulfill()
    }
    wait(for: [update3, update4], timeout: 10.0)
    let fetchedResult1 = dflat.fetch(for: MyGame.Sample.Monster.self).all()
    XCTAssert(fetchedResult1.count == 4)
    XCTAssertEqual(fetchedResult1[0].name, "name1")
    XCTAssertEqual(fetchedResult1[0].mana, 10)
    XCTAssertEqual(fetchedResult1[1].name, "name2")
    XCTAssertEqual(fetchedResult1[1].mana, 20)
    XCTAssertEqual(fetchedResult1[2].name, "name3")
    XCTAssertEqual(fetchedResult1[3].name, "name4")
    let fetchedResult2 = dflat.fetch(for: MyGame.SampleV2.Monster.self).all()
    XCTAssert(fetchedResult2.count == 4)
    XCTAssertEqual(fetchedResult1[0].name, "name1")
    XCTAssertEqual(fetchedResult1[0].mana, 10)
    XCTAssertEqual(fetchedResult2[1].name, "name2")
    XCTAssertEqual(fetchedResult1[1].mana, 20)
    XCTAssertEqual(fetchedResult2[2].name, "name3")
    XCTAssertEqual(fetchedResult2[3].name, "name4")
  }

  // Reads in a loop until the write finishes, so the write takes its locks while a read holds the
  // file.
  private func writeWhileReading(_ workspace: Workspace, name: String) -> Bool {
    let done = DispatchSemaphore(value: 0)
    var succeeded = false
    workspace.performChanges(
      [MyGame.Sample.Monster.self],
      changesHandler: { txnContext in
        let creationRequest = MyGame.Sample.MonsterChangeRequest.creationRequest()
        creationRequest.name = name
        creationRequest.color = .green
        txnContext.try(submit: creationRequest)
      }
    ) { success in
      succeeded = success
      done.signal()
    }
    while done.wait(timeout: .now()) == .timedOut {
      _ = workspace.fetch(for: MyGame.Sample.Monster.self).all()
    }
    return succeeded
  }

  func testWriteToNewFileWhileReading() {
    for _ in 0..<100 {
      let filePath = NSTemporaryDirectory().appending("\(UUID().uuidString).db")
      let workspace = SQLiteWorkspace(filePath: filePath, fileProtectionLevel: .noProtection)
      let succeeded = writeWhileReading(workspace, name: "name1")
      workspace.shutdown()
      // Byte 18 of the header is the file format write version: 2 is WAL, 1 is rollback.
      let version = FileManager.default.contents(atPath: filePath)?[18]
      for suffix in ["", "-wal", "-shm"] {
        try? FileManager.default.removeItem(atPath: filePath + suffix)
      }
      XCTAssertTrue(succeeded)
      XCTAssertEqual(version, 2)
      guard succeeded && version == 2 else { break }
    }
  }

  func testWriteToTruncatedFileWhileReading() {
    for _ in 0..<100 {
      let filePath = NSTemporaryDirectory().appending("\(UUID().uuidString).db")
      let first = SQLiteWorkspace(filePath: filePath, fileProtectionLevel: .noProtection)
      let firstSucceeded = writeWhileReading(first, name: "name1")
      // This leaves the file in rollback mode.
      first.shutdown(flags: [.truncate])
      let workspace = SQLiteWorkspace(filePath: filePath, fileProtectionLevel: .noProtection)
      let succeeded = writeWhileReading(workspace, name: "name2")
      let count = workspace.fetch(for: MyGame.Sample.Monster.self).all().count
      workspace.shutdown()
      for suffix in ["", "-wal", "-shm"] {
        try? FileManager.default.removeItem(atPath: filePath + suffix)
      }
      XCTAssertTrue(firstSucceeded)
      XCTAssertTrue(succeeded)
      XCTAssertEqual(count, 2)
      guard firstSucceeded && succeeded && count == 2 else { break }
    }
  }

  static let allTests = [
    ("testConcurrentUpdatesAAB", testConcurrentUpdatesAAB),
    ("testConcurrentUpdatesABB", testConcurrentUpdatesABB),
    ("testConcurrentUpdatesABBAB", testConcurrentUpdatesABBAB),
    ("testSQLiteWriteLock", testSQLiteWriteLock),
    ("testWriteToNewFileWhileReading", testWriteToNewFileWhileReading),
    ("testWriteToTruncatedFileWhileReading", testWriteToTruncatedFileWhileReading),
  ]
}

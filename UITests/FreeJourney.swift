#if targetEnvironment(simulator)
  import XCTest
  import StoreKitTest

  final class FreeJourney: XCTestCase {
    // Solve the six cells using only what VoiceOver exposes. The test has no
    // access to the seed, the game's bit masks, its save or its solver.
    private func solution(_ cells: [Bool]) throws -> [Int] {
      let choices = (1..<64).sorted { $0.nonzeroBitCount < $1.nonzeroBitCount }
      for bits in choices {
        let moves = cells.indices.filter { bits & (1 << $0) != 0 }
        var board = cells
        for i in moves {
          for j in board.indices {
            let distance = abs(i / 3 - j / 3) + abs(i % 3 - j % 3)
            if distance <= 1 { board[j].toggle() }
          }
        }
        if board.allSatisfy({ $0 }) { return moves }
      }
      throw NSError(domain: "UnsolvableCurrent", code: 1)
    }

    @MainActor func testFreePlayThenLocalMantle() throws {
      continueAfterFailure = false
      let session = try SKTestSession(configurationFileNamed: "Vivaio")
      session.resetToDefaultState()
      session.clearTransactions()
      session.disableDialogs = true
      let app = XCUIApplication()
      defer { app.terminate(); session.clearTransactions() }

      func tap(_ id: String) {
        let control = app.buttons[id].firstMatch
        XCTAssertTrue(control.waitForExistence(timeout: 45), id)
        let scroll = app.scrollViews.firstMatch
        if !control.isHittable && scroll.exists {
          if control.frame.minY < scroll.frame.minY { scroll.swipeDown() }
          else { scroll.swipeUp() }
        }
        control.tap()
      }
      func capture(_ name: String) {
        let image = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        image.name = name
        image.lifetime = .keepAlways
        add(image)
      }

      // No catalog and no entitlement, normal entry via the game controls.
      app.launch()
      XCTAssertFalse(app.buttons["menu-continue"].exists)
      tap("menu-new")
      tap("swim-pause")
      tap("grow")
      tap("culture-2")
      XCTAssertFalse(app.buttons["buy"].exists)
      XCTAssertFalse(app.buttons["starter"].exists)
      tap("current")
      var board = [Bool]()
      for index in 0..<6 {
        let cell = app.buttons["cell-\(index)"].firstMatch
        XCTAssertTrue(cell.waitForExistence(timeout: 10))
        let label = cell.label
        XCTAssertTrue(["Accesa", "Spenta"].contains(label), label)
        board.append(label == "Accesa")
      }
      XCTAssertTrue(board.contains(false))
      let moves = try solution(board)
      XCTAssertTrue((1...6).contains(moves.count))
      capture("FreeGrid")
      for move in moves { tap("cell-\(move)") }
      XCTAssertTrue(app.buttons["claim"].waitForExistence(timeout: 8))
      capture("FreePrize")
      tap("claim")
      XCTAssertTrue(app.staticTexts["Assimilata · +4 massa"].waitForExistence(timeout: 10))
      XCTAssertFalse(app.buttons["claim"].exists)
      XCTAssertFalse(app.buttons["current"].exists)
      XCTAssertFalse(app.buttons["echo"].exists)
      XCTAssertTrue(try session.allTransactions().isEmpty)
      capture("FreeReceipt")
      app.terminate()

      // In the same disposable simulator, enable only the local StoreKit catalog.
      app.launchArguments = ["--local-cultures", "--with-ocean"]
      app.launch()
      XCTAssertTrue(app.buttons["menu-continue"].waitForExistence(timeout: 45))
      tap("shop")
      tap("aurora")
      let owned = app.descendants(matching: .any)["owned"].firstMatch
      XCTAssertFalse(owned.exists)
      tap("buy")
      let accept = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Conferma'")).firstMatch
      XCTAssertTrue(accept.waitForExistence(timeout: 12))
      accept.tap()
      XCTAssertTrue(owned.waitForExistence(timeout: 25))
      tap("Indossa")
      XCTAssertTrue(app.buttons["Rimuovi"].waitForExistence(timeout: 10))
      capture("MantleBought")
      tap("shop-exit")
      Thread.sleep(forTimeInterval: 1)
      capture("MantleWorn")
      app.terminate()
      app.launch()
      tap("shop")
      tap("aurora")
      XCTAssertTrue(owned.waitForExistence(timeout: 25))
      XCTAssertTrue(app.buttons["Rimuovi"].waitForExistence(timeout: 10))
      tap("Rimuovi")
      XCTAssertTrue(app.buttons["Indossa"].waitForExistence(timeout: 10))
      tap("Indossa")
      let transactions = try session.allTransactions()
      XCTAssertEqual(transactions.count, 1)
      let payment = try XCTUnwrap(transactions.first)
      XCTAssertEqual(payment.productIdentifier, "it.cindrime.genesis.mantle.aurora")
      try session.refundTransaction(identifier: payment.identifier)
      XCTAssertTrue(owned.waitForNonExistence(timeout: 30))
      XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 10))
      XCTAssertFalse(app.buttons["Rimuovi"].exists)
      tap("shop-exit")
      Thread.sleep(forTimeInterval: 1)
      capture("MantleRemoved")
      tap("menu-continue")
      tap("swim-pause")
      tap("grow")
      let total = NSPredicate(format: "label MATCHES %@", "Biomassa +4")
      XCTAssertTrue(app.staticTexts.matching(total).firstMatch.waitForExistence(timeout: 8))
      XCTAssertFalse(app.buttons["starter"].exists)
      XCTAssertFalse(app.buttons["current"].exists)
      capture("FreePersisted")
    }
  }
#endif

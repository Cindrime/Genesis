#if targetEnvironment(simulator)
  import XCTest
  import StoreKitTest

  final class NurseryJourney: XCTestCase {
    @MainActor func testLocalCrops() throws {
      continueAfterFailure = false
      let session = try SKTestSession(configurationFileNamed: "Vivaio")
      session.resetToDefaultState()
      session.clearTransactions()
      session.disableDialogs = true
      let app = XCUIApplication()
      app.launchArguments = ["--local-cultures"]
      defer { app.terminate(); session.clearTransactions() }
      func press(_ id: String) {
        let b = app.buttons[id].firstMatch
        XCTAssertTrue(b.waitForExistence(timeout: 45), id)
        let scroll = app.scrollViews.firstMatch
        if !b.isHittable && scroll.exists {
          if b.frame.minY < scroll.frame.minY { scroll.swipeDown() } else { scroll.swipeUp() }
        }
        b.tap()
      }
      func photo(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
      }
      let owned = app.descendants(matching: .any)["owned"].firstMatch
      app.launch()
      let preview = app.staticTexts["recovery-preview"].firstMatch
      press("culture-1")
      XCTAssertTrue(preview.waitForExistence(timeout: 8))
      XCTAssertTrue(preview.label.contains("solo massa"))
      photo("Azzurra")
      press("culture-2")
      XCTAssertTrue(preview.waitForExistence(timeout: 8))
      photo("Corallina")
      press("culture-0")
      photo("Shop")
      press("buy")
      let accept = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Conferma'")).firstMatch
      XCTAssertTrue(accept.waitForExistence(timeout: 10))
      accept.tap()
      XCTAssertTrue(owned.waitForExistence(timeout: 25))
      photo("AcquistoLocale")
      app.terminate()
      app.launch()
      XCTAssertTrue(owned.waitForExistence(timeout: 25))
      press("restore")
      XCTAssertTrue(app.staticTexts["Acquisti ripristinati."].waitForExistence(timeout: 20))
      press("shop-exit")
      press("grow")
      press("starter")
      XCTAssertTrue(app.staticTexts["Assimilata · +6 massa"].waitForExistence(timeout: 5))
      XCTAssertFalse(app.buttons["starter"].exists)
      press("current")
      photo("Corrente")
      press("back-to-crops")
      press("echo")
      let symbols = ["Goccia","Luna","Luce","Foglia"]
      var sequence = [Int]()
      for i in 0..<5 {
        let glyph = app.descendants(matching: .any)["pattern-\(i)"].firstMatch
        XCTAssertTrue(glyph.waitForExistence(timeout: 6))
        sequence.append(try XCTUnwrap(symbols.firstIndex(of: glyph.label)))
      }
      photo("Eco")
      press("begin")
      for index in sequence { press("glyph-\(index)") }
      press("claim")
      XCTAssertTrue(app.staticTexts["Assimilata · +9 massa"].waitForExistence(timeout: 6))
      XCTAssertFalse(app.buttons["claim"].exists)
      photo("Resa")
      XCTAssertTrue(owned.waitForExistence(timeout: 10))
      let payment = try XCTUnwrap(session.allTransactions().first)
      try session.refundTransaction(identifier: payment.identifier)
      XCTAssertTrue(owned.waitForNonExistence(timeout: 20))
      XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 10))
      photo("Revoca")

      // The other two SKUs must unlock independently of the refunded one.
      // Starter doses are also available while the next puzzle is cooling down.
      for index in [1, 2] {
        press("culture-\(index)")
        XCTAssertFalse(owned.exists)
        press("buy")
        XCTAssertTrue(accept.waitForExistence(timeout: 10))
        accept.tap()
        XCTAssertTrue(owned.waitForExistence(timeout: 25))
        press("starter")
        XCTAssertTrue(app.staticTexts["Assimilata · +4 massa"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["starter"].exists)
        photo("Dose-\(index)")
      }
      press("culture-0")
      XCTAssertFalse(owned.exists)
      let total = NSPredicate(format: "label MATCHES %@", "Biomassa +23")
      XCTAssertTrue(app.staticTexts.matching(total).firstMatch.waitForExistence(timeout: 8))
    }
  }
#endif

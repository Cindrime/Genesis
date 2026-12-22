#if targetEnvironment(simulator)
  import XCTest
  import StoreKitTest

  final class RecoveryJourney: XCTestCase {
    @MainActor func testTreatmentAndApproval() throws {
      continueAfterFailure = false
      let session = try SKTestSession(configurationFileNamed: "Vivaio")
      session.resetToDefaultState()
      session.clearTransactions()
      session.disableDialogs = true
      let app = XCUIApplication()
      app.launchArguments = ["--local-cultures", "--recovery-fixture"]
      defer { app.terminate(); session.clearTransactions() }

      func tap(_ id: String) {
        let b = app.buttons[id].firstMatch
        XCTAssertTrue(b.waitForExistence(timeout: 40), id)
        let scroll = app.scrollViews.firstMatch
        if !b.isHittable && scroll.exists {
          if b.frame.minY < scroll.frame.minY { scroll.swipeDown() } else { scroll.swipeUp() }
        }
        b.tap()
      }
      func capture(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
      }
      func confirm() {
        tap("buy")
        let button = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Conferma'")).firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 12))
        button.tap()
      }
      let preview = app.staticTexts["recovery-preview"].firstMatch
      let receipt = app.staticTexts["recovery-receipt"].firstMatch
      let starter = app.buttons["starter"].firstMatch
      let owned = app.descendants(matching: .any)["owned"].firstMatch
      func has(_ element: XCUIElement, _ parts: [String]) {
        XCTAssertTrue(element.waitForExistence(timeout: 12))
        let text = element.label.replacingOccurrences(of: ",", with: ".")
        for part in parts { XCTAssertTrue(text.contains(part), text) }
      }

      session.askToBuyEnabled = true
      app.launch()
      tap("culture-1")
      has(preview, ["energia +32"])
      capture("EnergyPreview")
      confirm()
      XCTAssertTrue(app.staticTexts["In attesa di autorizzazione."].waitForExistence(timeout: 30))
      XCTAssertFalse(owned.exists)
      XCTAssertFalse(starter.exists)
      let request = try XCTUnwrap(session.allTransactions().first)
      capture("Pending")
      XCTAssertFalse(app.buttons["buy"].exists)
      XCTAssertTrue(app.buttons["check-approval"].exists)
      tap("culture-2")
      XCTAssertFalse(app.staticTexts["In attesa di autorizzazione."].exists)
      XCTAssertTrue(app.buttons["buy"].waitForExistence(timeout: 10))
      tap("culture-1")
      XCTAssertTrue(app.buttons["check-approval"].waitForExistence(timeout: 10))
      try session.approveAskToBuyTransaction(identifier: request.identifier)
      XCTAssertTrue(owned.waitForExistence(timeout: 35))
      tap("starter")
      has(receipt, ["energia +32"])
      has(preview, ["solo massa"])
      XCTAssertFalse(starter.exists)
      capture("EnergyGain")

      session.askToBuyEnabled = false
      tap("culture-2")
      let repair = ["salute +13", "sinistro +25%", "destro +12.5%"]
      has(preview, repair)
      XCTAssertFalse(owned.exists)
      XCTAssertFalse(receipt.exists)
      XCTAssertFalse(app.staticTexts["Acquisto verificato."].exists)
      capture("HealingPreview")
      confirm()
      XCTAssertTrue(owned.waitForExistence(timeout: 30))
      tap("starter")
      has(receipt, repair)
      has(preview, ["sinistro +25%"])
      XCTAssertFalse(preview.label.contains("salute"))
      XCTAssertFalse(preview.label.contains("destro"))
      capture("HealingGain")

      app.terminate()
      app.launch()
      tap("culture-1")
      XCTAssertTrue(owned.waitForExistence(timeout: 30))
      has(preview, ["solo massa"])
      XCTAssertFalse(starter.exists)
      tap("culture-2")
      XCTAssertTrue(owned.waitForExistence(timeout: 30))
      has(preview, ["sinistro +25%"])
      XCTAssertFalse(preview.label.contains("salute"))
      XCTAssertFalse(preview.label.contains("destro"))
      XCTAssertFalse(starter.exists)
      XCTAssertFalse(receipt.exists)
      let total = NSPredicate(format: "label MATCHES %@", "Biomassa +8")
      XCTAssertTrue(app.staticTexts.matching(total).firstMatch.waitForExistence(timeout: 10))
      capture("RecoverySaved")
    }
  }
#endif

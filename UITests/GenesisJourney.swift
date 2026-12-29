import XCTest

final class GenesisJourney: XCTestCase {
  #if targetEnvironment(simulator)
    // Only on a new simulator. Refuse to replace an existing run, even there.
    @MainActor func testFirstDive() throws {
      continueAfterFailure = false
      let app = XCUIApplication()
      func button(_ name: String) -> XCUIElement {
        let control = app.buttons[name].firstMatch
        XCTAssertTrue(control.waitForExistence(timeout: 40), "Missing control: \(name)")
        return control
      }
      func capture(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
      }

      app.launch()
      let newLife = button("menu-new")
      XCTAssertFalse(app.buttons["menu-continue"].exists)
      XCUIDevice.shared.orientation = .landscapeLeft
      Thread.sleep(forTimeInterval: 1)
      capture("01-Menu")
      button("shop").tap()
      button("aurora").tap()
      Thread.sleep(forTimeInterval: 1)
      capture("MantlePreview")
      button("shop-exit").tap()
      newLife.tap()
      let pause = button("swim-pause")
      let stick = app.descendants(matching: .any)["swim-stick"].firstMatch
      XCTAssertTrue(stick.waitForExistence(timeout: 10))
      capture("07-BeforeDrag")
      let center = stick.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
      let north = stick.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.1))
      center.press(forDuration: 0.1, thenDragTo: north, withVelocity: .fast, thenHoldForDuration: 1.4)
      capture("02-Swim")
      Thread.sleep(forTimeInterval: 0.65)
      capture("08-Coast")
      pause.tap()
      _ = button("Riprendi")
      XCUIDevice.shared.orientation = .landscapeRight
      Thread.sleep(forTimeInterval: 1.5)
      capture("03-Journal")
      XCTAssertTrue(app.staticTexts["mission-title"].waitForExistence(timeout: 10))
      button("grow").tap()
      _ = button("echo")
      capture("Missions-FreeNursery")
      button("shop-exit").tap()
      button("Fotocamera").tap()
      button("Griglia dei terzi").tap()
      button("Scatta").tap()
      _ = button("Esporta ultimo scatto")
      capture("04-Photo")
      button("Torna alla pausa").tap()
      _ = button("Riprendi")
      app.terminate()
      app.launch()
      button("menu-continue").tap()
      button("swim-lab").tap()
      button("gene-1").tap()
      XCTAssertTrue(app.staticTexts["Presa a distanza · più attrito"].waitForExistence(timeout: 10))
      capture("05-Lab")
      Thread.sleep(forTimeInterval: 0.65)
      capture("09-Preview")
      button("lab-return").tap()
      _ = button("swim-pause")
      XCUIDevice.shared.press(.home)
      XCTAssertTrue(app.wait(for: .runningBackground, timeout: 15))
      app.activate()
      _ = button("Riprendi")
      capture("06-Resumed")
    }
  #endif
}

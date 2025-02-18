import UIKit
import ReactBrownfield

class ViewController: UIViewController {
  
  override func viewDidLoad() {
    super.viewDidLoad()
    do {
      view = ReactBrownfieldRootViewManager.shared.loadView(
        moduleName: "BrownfieldRef",
        initialProps: nil,
        launchOptions: nil
      )
    } catch {
      #warning("TODO: Handle React Native loading failures")
    }
  }
}


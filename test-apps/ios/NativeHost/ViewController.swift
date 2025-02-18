import UIKit
import ReactBrownfield

class ViewController: UIViewController {
  var reactBrownfieldRootViewManager: ReactBrownfieldRootViewManager?
  
  override func viewDidLoad() {
    super.viewDidLoad()
    reactBrownfieldRootViewManager = ReactBrownfieldRootViewManager()
    do {
      view = reactBrownfieldRootViewManager!.loadView(
        moduleName: "BrownfieldRef",
        initialProps: nil,
        launchOptions: nil
      )
    } catch {
      #warning("TODO: Handle React Native loading failures")
    }
  }
}


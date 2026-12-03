import SceneKit
import UIKit

class GameScene: SCNScene {

    func createFloor() {
        let floor = SCNFloor()
        floor.firstMaterial?.diffuse.contents = UIColor.darkGray

        let floorNode = SCNNode(geometry: floor)
        rootNode.addChildNode(floorNode)
    }

    func createLight() {
        let light = SCNNode()
        light.light = SCNLight()
        light.light?.type = .omni
        light.position = SCNVector3(0, 10, 0)

        rootNode.addChildNode(light)
    }

    func setupWorld() {
        createFloor()
        createLight()
    }
}
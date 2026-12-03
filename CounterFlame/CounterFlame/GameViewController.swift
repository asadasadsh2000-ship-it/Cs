import UIKit
import SceneKit

class GameViewController: UIViewController {
    var sceneView: SCNView!
    var scene: SCNScene!
    var cameraNode: SCNNode!
    var playerNode: SCNNode!
    var moveVector = CGVector.zero
    var lookVector = CGVector.zero
    var score = 0
    var health = 100
    var enemies: [SCNNode] = []
    var hud: HUD!
    var lastTime: TimeInterval = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        setupScene()
        setupHUD()
        setupControls()
        spawnEnemies(count: 8)
        startLoop()
    }

    func setupScene() {
        sceneView = SCNView(frame: view.bounds)
        sceneView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sceneView.preferredFramesPerSecond = 60
        sceneView.antialiasingMode = .multisampling4X
        view.addSubview(sceneView)

        scene = SCNScene()
        sceneView.scene = scene
        sceneView.backgroundColor = .black

        let light = SCNNode()
        light.light = SCNLight()
        light.light!.type = .omni
        light.position = SCNVector3(0, 10, 0)
        scene.rootNode.addChildNode(light)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light!.type = .ambient
        ambient.light!.color = UIColor(white: 0.4, alpha: 1)
        scene.rootNode.addChildNode(ambient)

        let floor = SCNFloor()
        floor.firstMaterial?.diffuse.contents = UIColor.darkGray
        scene.rootNode.addChildNode(SCNNode(geometry: floor))

        cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera!.zFar = 200
        cameraNode.position = SCNVector3(0, 1.6, 0)
        scene.rootNode.addChildNode(cameraNode)

        playerNode = SCNNode()
        scene.rootNode.addChildNode(playerNode)

        let crosshair = SCNNode(geometry: SCNPlane(width: 0.01, height: 0.01))
        crosshair.geometry?.firstMaterial?.diffuse.contents = UIColor.red
        crosshair.position = SCNVector3(0, 0, -1)
        crosshair.constraints = [SCNBillboardConstraint()]
        cameraNode.addChildNode(crosshair)
    }

    func spawnEnemies(count: Int) {
        for _ in 0..<count {
            let box = SCNBox(width: 0.8, height: 1.6, length: 0.8, chamferRadius: 0.1)
            box.firstMaterial?.diffuse.contents = UIColor.systemOrange
            let enemy = SCNNode(geometry: box)
            let angle = Float.random(in: 0..<(.pi * 2))
            let radius = Float.random(in: 8...20)
            enemy.position = SCNVector3(cos(angle) * radius, 0.8, sin(angle) * radius)
            enemy.name = "enemy"
            scene.rootNode.addChildNode(enemy)
            enemies.append(enemy)
        }
    }

    func setupHUD() {
        hud = HUD(frame: view.bounds)
        hud.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        hud.update(score: score, health: health)
        view.addSubview(hud)
    }

    func setupControls() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(shoot))
        sceneView.addGestureRecognizer(tap)
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        sceneView.addGestureRecognizer(pan)
    }

    @objc func shoot() {
        let p = CGPoint(x: sceneView.bounds.midX, y: sceneView.bounds.midY)
        let hits = sceneView.hitTest(p, options: [.searchMode: SCNHitTestSearchMode.all.rawValue])
        if let hit = hits.first, hit.node.name == "enemy" {
            hit.node.removeFromParentNode()
            enemies.removeAll { $0 == hit.node }
            score += 10
            hud.update(score: score, health: health)
            if enemies.isEmpty { spawnEnemies(count: 8) }
        }
    }

    @objc func handlePan(_ g: UIPanGestureRecognizer) {
        let t = g.translation(in: view)
        lookVector = CGVector(dx: t.x * 0.002, dy: t.y * 0.002)
        g.setTranslation(.zero, in: view)
    }

    func startLoop() {
        sceneView.isPlaying = true
        sceneView.delegate = self
    }
}

extension GameViewController: SCNSceneRendererDelegate {
    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        let dt = lastTime == 0 ? 0 : Float(time - lastTime)
        lastTime = time
        guard dt > 0 else { return }

        let eulerY = cameraNode.eulerAngles.y - Float(lookVector.dx)
        let eulerX = max(min(cameraNode.eulerAngles.x - Float(lookVector.dy), .pi/2.2), -.pi/2.2)
        cameraNode.eulerAngles = SCNVector3(eulerX, eulerY, 0)
        lookVector = .zero

        for enemy in enemies {
            let dx = playerNode.position.x - enemy.position.x
            let dz = playerNode.position.z - enemy.position.z
            let dist = sqrt(dx*dx + dz*dz)
            if dist > 1.2 {
                enemy.position.x += dx / dist * 1.2 * dt
                enemy.position.z += dz / dist * 1.2 * dt
            } else {
                health -= Int(30 * dt)
                DispatchQueue.main.async { self.hud.update(score: self.score, health: self.health) }
                if health <= 0 { DispatchQueue.main.async { self.gameOver() } }
            }
        }
    }
}

extension GameViewController {
    func gameOver() {
        let alert = UIAlertController(title: "Game Over", message: "Счёт: \(score)", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Заново", style: .default) { _ in self.resetGame() })
        present(alert, animated: true)
    }
    func resetGame() {
        enemies.forEach { $0.removeFromParentNode() }
        enemies.removeAll()
        score = 0
        health = 100
        playerNode.position = SCNVector3(0, 0, 0)
        spawnEnemies(count: 8)
        hud.update(score: score, health: health)
    }
}
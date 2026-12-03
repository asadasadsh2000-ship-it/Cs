import UIKit

class HUD: UIView {
    private let scoreLabel = UILabel()
    private let healthLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear

        scoreLabel.frame = CGRect(x: 20, y: 60, width: 200, height: 40)
        scoreLabel.textColor = .white
        scoreLabel.font = .boldSystemFont(ofSize: 22)
        addSubview(scoreLabel)

        healthLabel.frame = CGRect(x: 20, y: 100, width: 200, height: 40)
        healthLabel.textColor = .red
        healthLabel.font = .boldSystemFont(ofSize: 22)
        addSubview(healthLabel)
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    func update(score: Int, health: Int) {
        scoreLabel.text = "SCORE: \(score)"
        healthLabel.text = "HP: \(health)"
    }
}
//
//  AnimView.swift
//  AnimatedLabel
//
//  Created by Anders Borum on 09/12/14.
//  Copyright (c) 2014 Anders Borum. All rights reserved.
//

import UIKit

// MARK: - AnimView (Internal Helper)

private class AnimView: UIView {
    var change: ((CGFloat) -> Void)?
    private var lastChange: TimeInterval = 0
    private var lastRatio: CGFloat = -1

    override init(frame: CGRect) {
        super.init(frame: .zero)
        backgroundColor = .clear
        isOpaque = false
        lastChange = Date.timeIntervalSinceReferenceDate
        lastRatio = -1
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func refreshAnimation() {
        let now = Date.timeIntervalSinceReferenceDate

        // Look for changes in presentation layer
        guard let presentationLayer = layer.presentation() else { return }
        let opacity = presentationLayer.opacity
        var ratio = CGFloat((opacity - 0.25) * 2.0)

        // Fix starting ratio, where presentation layer hasn't yet updated opacity
        if lastRatio < 0.0 && ratio < 0.0 {
            ratio = 0
        }

        if ratio != lastRatio && ratio >= 0.0 {
            lastChange = now
            lastRatio = ratio

            UIView.performWithoutAnimation {
                change?(ratio)
            }
        }

        // Animation finishes when there has been no changes for a while
        if now - lastChange >= 0.4 {
            // Animation has finished, we clean up by removing view
            removeFromSuperview()
            return
        }

        // Schedule update for next run-loop
        perform(#selector(refreshAnimation), with: nil, afterDelay: 0)
    }

    func startAnimation() {
        refreshAnimation()
    }
}

// MARK: - UIView Extension

extension UIView {
    /// Change block is called such that ratio changes from 0.0 to 1.0 alongside UIView animation
    /// and will be called as long as the ratio keeps changing.
    /// Note that for spring animations the ratio can get below 0.0 and above 1.0.
    ///
    /// Example usage to animate text showing how far we are in animation:
    /// ```
    /// label.change { ratio in
    ///     label.text = String(format: "%.2f", ratio)
    /// }
    /// ```
    func change(_ block: @escaping (CGFloat) -> Void) {
        let animator = AnimView()
        animator.change = block

        // Make alpha value of animator change along with current animation block from 0.25 -> 0.75
        UIView.performWithoutAnimation {
            animator.alpha = 0.25
            addSubview(animator)
        }
        animator.alpha = 0.75

        // Start polling each run-loop
        animator.startAnimation()
    }
}

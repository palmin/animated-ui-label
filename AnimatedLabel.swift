//
//  AnimatedLabel.swift
//  AnimatedLabel
//
//  Created by Anders Borum on 15/11/14.
//  Copyright (c) 2014 Anders Borum. All rights reserved.
//

import UIKit

open class AnimatedLabel: UILabel {

    private var targetText: String?

    // MARK: - Lifecycle

    open override func awakeFromNib() {
        super.awakeFromNib()
        targetText = super.text
    }

    // MARK: - Text Management

    /// Changes are animated when called inside animation block and change between
    /// current text and new text allows animation (animationContextFrom:to: returns non-nil)
    open override var text: String? {
        get {
            return targetText
        }
        set {
            setText(newValue)
        }
    }

    private func setText(_ text: String?) {
        // We do not animate when there are no changes or no previous value
        guard let currentText = super.text,
              !currentText.isEmpty,
              currentText != text else {
            super.text = text
            targetText = text
            return
        }

        // Store information and precalculate context
        let sourceText = currentText
        targetText = text

        guard let newText = text,
              let animationContext = animationContext(from: sourceText, to: newText) else {
            // We do not animate if there is no valid context
            super.text = text
            return
        }

        // Perform the animation
        change { [weak self] ratio in
            guard let self = self else { return }
            super.text = self.text(atRatio: ratio, context: animationContext,
                                   from: sourceText, to: newText)
        }
    }

    // MARK: - Animation Configuration

    /// Determine whether animation makes sense and pre-calculate object that makes
    /// it faster to calculate texts in-between source- and target- texts.
    /// When nil is returned no animation is performed, and if there is nothing to
    /// cache the empty string could be returned.
    ///
    /// Default implementation assumes the texts starts with a number and then have
    /// a shared trailer such that "100 apples" -> "50 apples" has the trailer " apples"
    /// and half-way in animation the text will be "75 apples" and returns an array with
    /// source and target value and shared trailing string as third element,
    /// but only text(atRatio:context:from:to:) needs to worry about these details.
    open func animationContext(from sourceText: String, to targetText: String) -> Any? {
        // Context is array containing source Double, target Double and shared
        // trailer String or nil if trailer does not match

        // Get leading number and trailer from sourceText
        let sourceScanner = Scanner(string: sourceText)
        sourceScanner.locale = Locale.current
        guard let sourceValue = sourceScanner.scanDouble() else { return nil }
        let sourceTrailer = String(sourceText[sourceScanner.currentIndex...])

        // Get leading number and trailer from targetText
        let targetScanner = Scanner(string: targetText)
        targetScanner.locale = Locale.current
        guard let targetValue = targetScanner.scanDouble() else { return nil }
        let targetTrailer = String(targetText[targetScanner.currentIndex...])

        // Make sure trailers match
        guard sourceTrailer == targetTrailer else { return nil }

        // We have context
        return [sourceValue, targetValue, sourceTrailer] as [Any]
    }

    /// Override to control how text changes between source and target value,
    /// where ratio starts at 0.0 (all fromText) and ends at 1.0 (all targetText).
    ///
    /// Default implementation assumes the texts starts with a number and then have
    /// a shared trailer such that "100 apples" -> "50 apples" has the trailer " apples"
    /// and half-way in animation the text will be "75 apples".
    open func text(atRatio ratio: CGFloat, context: Any,
                   from sourceText: String, to targetText: String) -> String {
        // Unwrap context
        guard let array = context as? [Any],
              array.count >= 3,
              let source = array[0] as? Double,
              let target = array[1] as? Double,
              let trailer = array[2] as? String else {
            return targetText
        }

        // Calculate interpolated value
        let value = source + Double(ratio) * (target - source)
        return String(format: "%d%@", Int(value), trailer)
    }
}

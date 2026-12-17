//
//  ScrollRevealEditorBehaviors.swift
//  ZavalaTests
//
//  ED-240: revealing a row that is off-screen scrolls just enough to bring the whole row into
//  view, on whichever axis it is off-screen. The editor's list layout only scrolls vertically
//  today, but the reveal must not assume that, because the tree layout scrolls horizontally.
//
//  This drives EditorCollectionView's reveal helper on stub layouts. It is not reached through
//  an EditorViewController action yet, because no editor path reveals a row horizontally.
//

import Foundation
import Testing
import UIKit
@testable import Zavala

@MainActor
@Suite("Scroll reveal")
struct ScrollRevealEditorBehaviors {

	/// The axis the row is off-screen on. Horizontal uses a wide row layout; vertical uses a list.
	enum RevealAxis: CaseIterable, CustomTestStringConvertible {
		case horizontal
		case vertical

		var testDescription: String {
			switch self {
			case .horizontal: "horizontal"
			case .vertical: "vertical"
			}
		}
	}

	@Test("ED-240 A row that is off-screen is scrolled just enough to bring it fully into view, on either axis",
		  arguments: RevealAxis.allCases)
	func ed240(axis: RevealAxis) {
		let layout = UICollectionViewFlowLayout()
		switch axis {
		case .horizontal:
			layout.scrollDirection = .horizontal
			layout.itemSize = CGSize(width: 200, height: 100)
		case .vertical:
			layout.scrollDirection = .vertical
			layout.itemSize = CGSize(width: 300, height: 100)
		}
		layout.minimumLineSpacing = 0

		let (collectionView, dataSource) = makeCollectionView(layout: layout, itemCount: 50)
		let row = IndexPath(item: 40, section: 0)
		collectionView.layoutIfNeeded()
		#expect(!collectionView.isVisible(indexPath: row), "Precondition: the row should start off-screen")

		collectionView.scrollItemToVisible(at: row, animated: false)
		collectionView.layoutIfNeeded()

		#expect(collectionView.isVisible(indexPath: row), "The row should be brought into view")
		#expect(wholeRowIsVisible(collectionView, row), "The whole row should fit on screen, not just part of it")
		let offset = axis == .horizontal ? collectionView.contentOffset.x : collectionView.contentOffset.y
		#expect(offset > 0, "The reveal should scroll \(axis.testDescription)")
		withExtendedLifetime(dataSource) {} // UICollectionView holds its dataSource weakly.
	}

	// MARK: Helpers

	/// True when the row's whole frame lies inside the visible rectangle, on both axes.
	private func wholeRowIsVisible(_ collectionView: UICollectionView, _ indexPath: IndexPath) -> Bool {
		guard let frame = collectionView.layoutAttributesForItem(at: indexPath)?.frame else { return false }
		let visible = CGRect(origin: collectionView.contentOffset, size: collectionView.bounds.size)
		return visible.contains(frame)
	}

	private func makeCollectionView(layout: UICollectionViewLayout, itemCount: Int) -> (EditorCollectionView, StubDataSource) {
		let collectionView = EditorCollectionView(frame: CGRect(x: 0, y: 0, width: 400, height: 300), collectionViewLayout: layout)
		let dataSource = StubDataSource(itemCount: itemCount)
		collectionView.dataSource = dataSource
		collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: StubDataSource.reuseIdentifier)
		return (collectionView, dataSource)
	}

}

private final class StubDataSource: NSObject, UICollectionViewDataSource {

	static let reuseIdentifier = "StubCell"

	private let itemCount: Int

	init(itemCount: Int) {
		self.itemCount = itemCount
	}

	func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
		itemCount
	}

	func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
		collectionView.dequeueReusableCell(withReuseIdentifier: Self.reuseIdentifier, for: indexPath)
	}

}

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

	@Test("ED-240 A row that is off-screen is scrolled just enough to bring it fully into view, on either axis")
	func ed240() {
		// Horizontal: the row is 8000 pt to the right of the start, in a 400 pt wide view.
		let horizontalLayout = UICollectionViewFlowLayout()
		horizontalLayout.scrollDirection = .horizontal
		horizontalLayout.itemSize = CGSize(width: 200, height: 100)
		horizontalLayout.minimumLineSpacing = 0

		let (horizontalView, horizontalSource) = makeCollectionView(layout: horizontalLayout, itemCount: 50)
		let rightRow = IndexPath(item: 40, section: 0)
		horizontalView.layoutIfNeeded()
		#expect(!horizontalView.isVisible(indexPath: rightRow), "Precondition: the row should start off-screen to the right")

		horizontalView.scrollItemToVisible(at: rightRow, animated: false)
		horizontalView.layoutIfNeeded()

		#expect(horizontalView.isVisible(indexPath: rightRow), "The row to the right should be brought into view")
		#expect(wholeRowIsVisible(horizontalView, rightRow), "The whole row should fit on screen, not just part of it")
		#expect(horizontalView.contentOffset.x > 0, "The reveal should scroll horizontally")
		withExtendedLifetime(horizontalSource) {} // UICollectionView holds its dataSource weakly.

		// Vertical: the row is below the bottom edge of a list.
		let verticalLayout = UICollectionViewFlowLayout()
		verticalLayout.scrollDirection = .vertical
		verticalLayout.itemSize = CGSize(width: 300, height: 100)
		verticalLayout.minimumLineSpacing = 0

		let (verticalView, verticalSource) = makeCollectionView(layout: verticalLayout, itemCount: 50)
		let belowRow = IndexPath(item: 40, section: 0)
		verticalView.layoutIfNeeded()
		#expect(!verticalView.isVisible(indexPath: belowRow), "Precondition: the row should start below the screen")

		verticalView.scrollItemToVisible(at: belowRow, animated: false)
		verticalView.layoutIfNeeded()

		#expect(verticalView.isVisible(indexPath: belowRow), "The row below should be brought into view")
		#expect(wholeRowIsVisible(verticalView, belowRow), "The whole row should fit on screen, not just part of it")
		#expect(verticalView.contentOffset.y > 0, "The reveal should scroll vertically")
		withExtendedLifetime(verticalSource) {} // UICollectionView holds its dataSource weakly.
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

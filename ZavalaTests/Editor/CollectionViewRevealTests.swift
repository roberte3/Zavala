//
//  CollectionViewRevealTests.swift
//  ZavalaTests
//
//  The editor must be able to bring a row into view on either axis without knowing which
//  compositional layout it is using. These tests use a stub layout so the reveal is checked
//  against plain UICollectionView behavior, not the editor's vertical list.
//

import Foundation
import Testing
import UIKit
@testable import Zavala

@MainActor
@Suite("Reveal an item on both axes")
struct CollectionViewRevealTests {

	@Test("An item off-screen to the right is brought into view")
	func revealsItemOffScreenHorizontally() {
		let layout = UICollectionViewFlowLayout()
		layout.scrollDirection = .horizontal
		layout.itemSize = CGSize(width: 200, height: 100)
		layout.minimumLineSpacing = 0

		let (collectionView, dataSource) = makeCollectionView(layout: layout, itemCount: 50)
		let indexPath = IndexPath(item: 40, section: 0)
		collectionView.layoutIfNeeded()
		#expect(!collectionView.isVisible(indexPath: indexPath), "Precondition: the item should start off-screen")

		collectionView.scrollItemToVisible(at: indexPath, animated: false)
		collectionView.layoutIfNeeded()

		#expect(collectionView.isVisible(indexPath: indexPath))
		#expect(collectionView.contentOffset.x > 0, "The reveal should scroll horizontally")
		withExtendedLifetime(dataSource) {} // UICollectionView holds its dataSource weakly.
	}

	@Test("An item below the screen is brought into view in a vertical list")
	func revealsItemOffScreenVertically() {
		let layout = UICollectionViewFlowLayout()
		layout.scrollDirection = .vertical
		layout.itemSize = CGSize(width: 300, height: 100)
		layout.minimumLineSpacing = 0

		let (collectionView, dataSource) = makeCollectionView(layout: layout, itemCount: 50)
		let indexPath = IndexPath(item: 40, section: 0)
		collectionView.layoutIfNeeded()
		#expect(!collectionView.isVisible(indexPath: indexPath), "Precondition: the item should start off-screen")

		collectionView.scrollItemToVisible(at: indexPath, animated: false)
		collectionView.layoutIfNeeded()

		#expect(collectionView.isVisible(indexPath: indexPath))
		#expect(collectionView.contentOffset.y > 0, "The reveal should scroll vertically")
		withExtendedLifetime(dataSource) {} // UICollectionView holds its dataSource weakly.
	}

	// MARK: Helpers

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

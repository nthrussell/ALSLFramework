//
//  ShoppingListViewTests.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Testing
@testable import ALSLFramework
import Foundation

struct ShoppingListViewTests {
    
    @Test func testInitialization() async throws {
        let vm = ShoppingListViewModel()
        let view = await ShoppingListView(viewModel: vm)
        
        await #expect(view.viewModel === vm)
        await #expect(view.subviews.contains(view.searchBar))
        await #expect(view.subviews.contains(view.tableView))
        await #expect(view.tableView.dataSource === view)
        await #expect(view.tableView.delegate === view)
    }
    
    @Test func testSearchBarDelegate() async throws {
        let vm = ShoppingListViewModel()
        let view = await ShoppingListView(viewModel: vm)
        
        await view.searchBar(view.searchBar, textDidChange: "test")
        #expect(vm.searchText == "test")
        
        await view.searchBarCancelButtonClicked(view.searchBar)
        #expect(vm.searchText == "")
        await #expect(view.searchBar.text == "")
    }
    
    @Test func testSwitchActions() async throws {
        let vm = ShoppingListViewModel()
        
        let view = await MainActor.run {
            let view = ShoppingListView(viewModel: vm)
            return view
        }
        
        await MainActor.run {
            view.boughtSwitchButton.isOn = true
            view.boughtSwitchValueChanged(view.boughtSwitchButton)
            #expect(vm.showPurchasedItems == true)
        }
        
        await MainActor.run {
            view.sortSwitchButton.isOn = true
            view.sortSwitchValueChanged(view.sortSwitchButton)
            #expect(vm.sortAscending == true)
        }
    }
    
    @Test func testTableViewDataSource() async throws {
        let vm = ShoppingListViewModel()
        let item = ShoppingItemModel(
            name: "Test Item",
            quantity: 1,
            note: "Test Note",
            isBought: false,
            buyingDate: Date()
        )
        vm.itemArray = [item]
        
        let view = await ShoppingListView(viewModel: vm)
        
        let rows = await view.tableView(view.tableView, numberOfRowsInSection: 0)
        #expect(rows == 1)
        
        let cell = await view.tableView(view.tableView, cellForRowAt: IndexPath(row: 0, section: 0)) as! ShoppingListCell
        await #expect(cell.nameLabel.text == "Test Item")
        await #expect(cell.quantityLabel.text == "Qty: 1")
        await #expect(cell.noteLabel.text == "Test Note")
        await #expect(cell.switchButton.isOn == false)
    }
    
    @Test func testTableViewDelegate() async throws {
        let vm = ShoppingListViewModel()
        let item = ShoppingItemModel(
            name: "Test Item",
            quantity: 1,
            note: "Test Note",
            isBought: false,
            buyingDate: Date()
        )
        vm.itemArray = [item]
        
        let view = await ShoppingListView(viewModel: vm)
        
        let height = await view.tableView(view.tableView, heightForRowAt: IndexPath(row: 0, section: 0))
        #expect(height == 130)
    }
    
    @Test func testCellConfiguration() async throws {
        let cell = await ShoppingListCell(style: .default, reuseIdentifier: ShoppingListCell.identifier)
        
        await #expect(cell.contentView.subviews.contains(cell.cellContainerView))
        await #expect(cell.cellContainerView.subviews.contains(cell.nameLabel))
        await #expect(cell.cellContainerView.subviews.contains(cell.quantityLabel))
        await #expect(cell.cellContainerView.subviews.contains(cell.noteLabel))
        await #expect(cell.cellContainerView.subviews.contains(cell.itemBoughtLabel))
        await #expect(cell.cellContainerView.subviews.contains(cell.switchButton))
        await #expect(cell.cellContainerView.subviews.contains(cell.timeLabel))
        
        await #expect(cell.switchButton.isEnabled == false)
    }
    
    
    @Test func testSwipeActions() async throws {
        let vm = ShoppingListViewModel()
        let item = ShoppingItemModel(
            name: "Test Item",
            quantity: 1,
            note: "Test Note",
            isBought: false,
            buyingDate: Date()
        )
        vm.itemArray = [item]
        
        let view = await ShoppingListView(viewModel: vm)
        
        let config = await view.tableView(view.tableView, trailingSwipeActionsConfigurationForRowAt: IndexPath(row: 0, section: 0))
        await #expect(config?.actions.count == 2)
        await #expect(config?.actions[0].title == "Delete")
        await #expect(config?.actions[1].title == "Edit")
    }
}

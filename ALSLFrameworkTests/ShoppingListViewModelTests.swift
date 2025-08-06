//
//  ShoppingListViewModelTests.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Testing
@testable import ALSLFramework
import Foundation

struct ShoppingListViewModelTests {
    
    @Test func testInitialState() async throws {
        let mockRepository = MockRepository()
        let viewModel = ShoppingListViewModel(repository: mockRepository)
        
        #expect(viewModel.itemArray.isEmpty)
        #expect(viewModel.searchText.isEmpty)
        #expect(viewModel.showPurchasedItems == false)
        #expect(viewModel.sortAscending == true)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error == nil)
    }
    
    @Test func testGetAllItemsSuccess() async throws {
        let mockRepository = MockRepository()
        let testItems = [
            ShoppingItemModel(name: "Milk", quantity: 1, note: "Organic", isBought: false, buyingDate: Date()),
            ShoppingItemModel(name: "Eggs", quantity: 12, note: nil, isBought: true, buyingDate: Date())
        ]
        mockRepository.fetchItemsResult = .success(testItems)
        
        let viewModel = ShoppingListViewModel(repository: mockRepository)
        
        try await viewModel.getAllItems()
        
        #expect(viewModel.itemArray.count == 2)
        #expect(viewModel.itemArray[0].name == "Milk")
        #expect(viewModel.itemArray[1].name == "Eggs")
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error == nil)
    }
    
    @Test func testGetAllItemsFailure() async throws {
        let mockRepository = MockRepository()
        let testError = NSError(domain: "TestError", code: 500)
        mockRepository.fetchItemsResult = .failure(testError)
        
        let viewModel = ShoppingListViewModel(repository: mockRepository)
        
        try await viewModel.getAllItems()
        
        #expect(viewModel.itemArray.isEmpty)
        #expect(viewModel.error != nil)
        #expect(viewModel.isLoading == false)
    }
    
    @Test func testSaveItemSuccess() async throws {
        let mockRepository = MockRepository()
        let viewModel = ShoppingListViewModel(repository: mockRepository)
        let testItem = ShoppingItemModel(name: "Bread", quantity: 1, note: "Whole wheat", isBought: false, buyingDate: Date())
        
        mockRepository.fetchItemsResult = .success([testItem])
        
        try await viewModel.saveItem(data: testItem)
        
        #expect(mockRepository.savedItems.count == 1)
        #expect(mockRepository.savedItems[0].name == "Bread")
        #expect(viewModel.itemArray.count == 1)
        #expect(viewModel.error == nil)
    }
    
    @Test func testUpdateItemSuccess() async throws {
        let mockRepository = MockRepository()
        let viewModel = ShoppingListViewModel(repository: mockRepository)
        let oldItem = ShoppingItemModel(name: "Milk", quantity: 1, note: "Regular", isBought: false, buyingDate: Date())
        let newItem = ShoppingItemModel(name: "Milk", quantity: 2, note: "Organic", isBought: true, buyingDate: Date())
        
        mockRepository.fetchItemsResult = .success([oldItem])
        try await viewModel.getAllItems()
        
        mockRepository.fetchItemsResult = .success([newItem])
        try await viewModel.updateItem(oldData: oldItem, newData: newItem)
        
        #expect(mockRepository.savedItems.count == 1)
        #expect(mockRepository.savedItems[0].quantity == 2)
        #expect(mockRepository.savedItems[0].note == "Organic")
        #expect(mockRepository.savedItems[0].isBought == true)
        #expect(viewModel.itemArray[0].quantity == 2)
        #expect(viewModel.error == nil)
    }
    
    @Test func testDeleteItemSuccess() async throws {
        let mockRepository = MockRepository()
        let viewModel = ShoppingListViewModel(repository: mockRepository)
        let testItem = ShoppingItemModel(name: "Eggs", quantity: 12, note: nil, isBought: true, buyingDate: Date())
        
        mockRepository.fetchItemsResult = .success([testItem])
        try await viewModel.getAllItems()
        
        mockRepository.fetchItemsResult = .success([])
        try await viewModel.deleteItem(data: testItem)
        
        #expect(mockRepository.deletedItemName == "Eggs")
        #expect(viewModel.itemArray.isEmpty)
        #expect(viewModel.error == nil)
    }
    
    @Test func testDisplayedItemsFiltering() async throws {
        let mockRepository = MockRepository()
        let viewModel = ShoppingListViewModel(repository: mockRepository)
        
        let items = [
            ShoppingItemModel(name: "Apple", quantity: 5, note: "Red", isBought: false, buyingDate: Date()),
            ShoppingItemModel(name: "Banana", quantity: 6, note: "Yellow", isBought: true, buyingDate: Date()),
            ShoppingItemModel(name: "Orange", quantity: 4, note: "Juicy", isBought: false, buyingDate: Date())
        ]
        
        mockRepository.fetchItemsResult = .success(items)
        try await viewModel.getAllItems()
        
        viewModel.showPurchasedItems = false
        #expect(viewModel.displayedItems.count == 2)
        #expect(viewModel.displayedItems.allSatisfy { !$0.isBought })
        
        viewModel.showPurchasedItems = true
        #expect(viewModel.displayedItems.count == 3)
        
        viewModel.searchText = "app"
        #expect(viewModel.displayedItems.count == 1)
        #expect(viewModel.displayedItems[0].name == "Apple")
        
        viewModel.searchText = "yell"
        #expect(viewModel.displayedItems.count == 1)
        #expect(viewModel.displayedItems[0].name == "Banana")
        
        viewModel.searchText = ""
        let dates = [Date().addingTimeInterval(-100), Date(), Date().addingTimeInterval(100)]
        let sortedItems = [
            ShoppingItemModel(name: "First", quantity: 1, note: nil, isBought: false, buyingDate: dates[0]),
            ShoppingItemModel(name: "Second", quantity: 1, note: nil, isBought: false, buyingDate: dates[1]),
            ShoppingItemModel(name: "Third", quantity: 1, note: nil, isBought: false, buyingDate: dates[2])
        ]
        
        mockRepository.fetchItemsResult = .success(sortedItems)
        try await viewModel.getAllItems()
        
        viewModel.sortAscending = true
        #expect(viewModel.displayedItems[0].name == "First")
        #expect(viewModel.displayedItems[2].name == "Third")
        
        viewModel.sortAscending = false
        #expect(viewModel.displayedItems[0].name == "Third")
        #expect(viewModel.displayedItems[2].name == "First")
    }
    
    @Test func testSyncWithRemote() async throws {
        let mockRepository = MockRepository()
        let viewModel = ShoppingListViewModel(repository: mockRepository)
        
        await viewModel.syncWithRemote()
        
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error == nil)
        
        let testError = NSError(domain: "SyncError", code: 500)
        mockRepository.syncWithRemoteResult = .failure(testError)
        
        await viewModel.syncWithRemote()
        
        #expect(viewModel.error != nil)
        #expect(viewModel.isLoading == false)
    }
}

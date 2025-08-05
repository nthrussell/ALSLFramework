//
//  Factory.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 5/8/25.
//

import UIKit

public enum ShoppingListFactory {
    public static func makeViewController() -> ShoppingListFactoryProtocol {
        return ShoppingListViewController()
    }
}

public protocol ShoppingListFactoryProtocol: AnyObject {
    func present(from parent: UIViewController)
}


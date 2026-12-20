//
//  UserManager.swift
//  FineGuard
//
//  Created by Onyekachi Darlington Okanu on 16/03/2026.
//

import Foundation

// Notification used when user profile changes
extension Notification.Name {
    static let userReset = Notification.Name("userReset")
}

class UserManager {

    static let shared = UserManager()

    func saveUser(_ user: User) {

        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: "savedUser")
        }
    }

    func loadUser() -> User? {

        if let data = UserDefaults.standard.data(forKey: "savedUser"),
           let user = try? JSONDecoder().decode(User.self, from: data) {

            return user
        }

        return nil
    }

    func deleteUser() {

        UserDefaults.standard.removeObject(forKey: "savedUser")

        NotificationCenter.default.post(name: .userReset, object: nil)
    }
}

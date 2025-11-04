//
//  Note.swift
//  AttributedStringDemo
//
//  Created by Lionel Ng on 4/11/25.
//

import Foundation
import SwiftData

@Model
final class Note: Identifiable {
    var id: UUID = UUID()
    var title: String
    
    @Attribute(.externalStorage) private var contentData: Data?
    
    var content: AttributedString {
        get {
            guard let data = contentData else {
                return AttributedString()
            }
            
            do {
                let decoded = try JSONDecoder().decode(AttributedString.self, from: data)
                return decoded
            } catch {
                print("Failed to decode AttributedString: \(error)")
                return AttributedString()
            }
        }
        set {
            do {
                contentData = try JSONEncoder().encode(newValue)
            } catch {
                print("Failed to encode AttributedString: \(error)")
                contentData = nil
            }
        }
    }
    
    init(title: String = "", content: AttributedString = AttributedString()) {
        self.title = title
        self.content = content
    }
    
    convenience init() {
        self.init(title: "New Note", content: "")
    }
}

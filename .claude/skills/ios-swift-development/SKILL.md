---
name: ios-swift-development
description: Best practices for modern iOS Swift development with SwiftUI, MVVM, and async/await. Use when developing iOS apps or working with Swift/SwiftUI code.
---

# iOS Swift Development

## Instructions

* Use SwiftUI for UI.
* Implement MVVM architecture.
* Use async/await.
* Use CoreData for local persistence.
* Store sensitive data in Keychain.
* Handle errors gracefully.
* Use @StateObject for ViewModels.
* Validate API responses.
* Test on multiple iOS versions.

## Best Practices

### SwiftUI Views
- Keep views small and focused
- Extract reusable components
- Use proper property wrappers, new Observable macro: @State, @Bindable, @Observable 

### MVVM Architecture
- ViewModels should be @Observable classes
- Views should only handle UI logic
- Business logic belongs in ViewModels or separate services

### Async/Await
- Use structured concurrency with Task
- Handle cancellation properly
- Avoid mixing async/await with completion handlers

### Security
- Never hardcode sensitive data
- Use Keychain for tokens and credentials
- Validate all user input

### Error Handling
- Use Result types for operations that can fail
- Provide user-friendly error messages
- Log errors appropriately

### CoreData
- Use NSPersistentContainer for setup
- Perform fetch requests on background contexts for heavy operations
- Use @FetchRequest in SwiftUI views for automatic updates
- Always save on the correct context (main vs background)
- Use NSManagedObjectContext.perform or performAndWait for thread safety
- Create a single shared persistent container
- Handle merge conflicts appropriately
- Use batch operations for bulk updates/deletes

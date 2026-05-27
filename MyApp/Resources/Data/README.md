# Data Resources

Place JSON, plist, or other data files here.

Example: API mock data for testing:
```json
{
  "users": [
    {
      "id": "1",
      "email": "user@example.com",
      "username": "john_doe"
    }
  ]
}
```

Load in code:
```swift
if let url = Bundle.main.url(forResource: "users", withExtension: "json"),
   let data = try? Data(contentsOf: url) {
    let users = try JSONDecoder().decode([User].self, from: data)
}
```

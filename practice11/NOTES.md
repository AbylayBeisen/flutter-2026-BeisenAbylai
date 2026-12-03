# Practice 11: Notes

## Level 1: Postman Analysis

### Top-level User fields
| Field | JSON Type | Dart Type | Nullable? |
| :--- | :--- | :--- | :--- |
| id | int | int | No |
| name | String | String | No |
| username | String | String | No |
| email | String | String | No |
| address | Object | Address | No |
| phone | String | String | No |
| website | String | String? | Yes |
| company | Object | Record | No |

### Address fields
| Field | JSON Type | Dart Type | Nullable? |
| :--- | :--- | :--- | :--- |
| street | String | String | No |
| suite | String | String | No |
| city | String | String | No |
| zipcode | String | String | No |
| geo | Object | Geo | No |

### Geo fields
| Field | JSON Type | Dart Type | Nullable? |
| :--- | :--- | :--- | :--- |
| lat | String | double | No |
| lng | String | double | No |

### Statuses and Responses
- GET /users/999: Status 404 Not Found, body `{}`.
- POST /users: Status 201 Created, server returns the sent JSON with an added `id` field (e.g. `11`).
- GET /users?id=3: Returns a JSON array containing a single user object (`List<dynamic>` of length 1), not a direct object.
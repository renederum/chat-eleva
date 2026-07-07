# Chat List (Delta)

## MODIFIED Requirements

### Requirement: Home page displays conversation list from persisted data
The system SHALL display the home page (`/home`) as a list of conversations derived from persisted message history. Each conversation SHALL represent a contact with whom the user has exchanged messages.

#### Scenario: Home page shows conversations from DB
- **WHEN** the user has persisted messages with contacts
- **THEN** the home page SHALL display each contact as a conversation tile with avatar, display name, last message preview (text), relative timestamp, and delivery status indicator for the last outgoing message

#### Scenario: Conversation tile status icons
- **WHEN** the last outgoing message has status `pending`
- **THEN** the conversation tile SHALL show a clock icon

- **WHEN** the last outgoing message has status `sent`
- **THEN** the conversation tile SHALL show a single checkmark icon

- **WHEN** the last outgoing message has status `received`
- **THEN** the conversation tile SHALL show a double checkmark icon

- **WHEN** the last outgoing message has status `read`
- **THEN** the conversation tile SHALL show a blue double checkmark icon

- **WHEN** the last outgoing message has status `failed`
- **THEN** the conversation tile SHALL show an error icon

#### Scenario: Conversations persist across restarts
- **WHEN** the user reopens the app after closing it
- **THEN** the home page SHALL display conversation tiles based on persisted messages rather than starting empty

#### Scenario: Conversation sorted by recency
- **WHEN** the user receives or sends a new message
- **THEN** that conversation SHALL move to the top of the list

#### Scenario: Empty state when no messages
- **WHEN** the user has no persisted messages with any contact
- **THEN** the home page SHALL show a message "No conversations yet. Tap + to find contacts."

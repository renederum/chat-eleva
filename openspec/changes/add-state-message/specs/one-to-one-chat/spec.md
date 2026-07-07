# One-to-One Chat (Delta)

## MODIFIED Requirements

### Requirement: Send text messages
The system SHALL allow the user to type and send a text message to the contact. Messages SHALL be sent via XMPP MessageStanza with type CHAT. The message SHALL be persisted locally immediately with status `pending`, and updated to `sent` on server acknowledgment.

#### Scenario: Send button persists and sends message
- **WHEN** the user types text and taps the send button
- **THEN** the system SHALL persist the message locally with status `pending`, send it via XMPP, update status to `sent`, and clear the input field

#### Scenario: Send failure shows failed state
- **WHEN** sending a message via XMPP fails
- **THEN** the system SHALL update the message status to `failed` locally, display a failure indicator in the UI, and queue the message for automatic retry

#### Scenario: Empty input disabled
- **WHEN** the text input field is empty
- **THEN** the send button SHALL be disabled

#### Scenario: Send on Enter
- **WHEN** the user presses Enter/Submit on the keyboard with non-empty text
- **THEN** the system SHALL send the message (same as tapping send)

#### Scenario: Retry failed message
- **WHEN** connectivity is restored and the message status is `failed`
- **THEN** the system SHALL attempt to resend the message automatically, updating status to `sent` on success

### Requirement: Message delivery status
The system SHALL display the delivery status of each outgoing message visually with distinct icons for each state.

#### Scenario: Pending indicator
- **WHEN** a message has status `pending`
- **THEN** the system SHALL display a clock icon next to the message

#### Scenario: Sent indicator
- **WHEN** a message has status `sent`
- **THEN** the system SHALL display a single checkmark icon next to the message

#### Scenario: Received indicator
- **WHEN** a message has status `received`
- **THEN** the system SHALL display a double checkmark icon next to the message

#### Scenario: Read indicator
- **WHEN** a message has status `read`
- **THEN** the system SHALL display a blue double checkmark icon next to the message

#### Scenario: Failed indicator with retry action
- **WHEN** a message has status `failed`
- **THEN** the system SHALL display an error icon; tapping it SHALL retry sending the message

#### Scenario: Status updates in real time
- **WHEN** a delivery receipt or chat marker stanza is received for an outgoing message
- **THEN** the system SHALL update the status icon in the UI without requiring a page refresh

## ADDED Requirements

### Requirement: Delivery receipt handling
The system SHALL listen for XEP-0184 delivery receipt stanzas and advance message status from `sent` to `received`.

#### Scenario: Receipt advances status
- **WHEN** the XMPP server delivers a delivery receipt stanza (XEP-0184 `<received/>`) referencing an outgoing message
- **THEN** the system SHALL update that message's status from `sent` to `received` in the local database and UI

### Requirement: Chat marker handling
The system SHALL listen for XEP-0333 chat marker stanzas and advance message status from `received` to `read`.

#### Scenario: Read marker advances status
- **WHEN** the XMPP server delivers a chat marker stanza (XEP-0333 `<displayed/>`) referencing a received message
- **THEN** the system SHALL update that message's status from `received` to `read` in the local database and UI

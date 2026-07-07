# Message Archive (Delta)

## MODIFIED Requirements

### Requirement: Local message persistence
The system SHALL persist all sent and received messages to a local SQLite database so that message history survives app restart and network disconnect.

#### Scenario: Message persisted on send
- **WHEN** the user sends a message
- **THEN** the system SHALL store the message in the local database with status `pending`

#### Scenario: Message persisted on receive
- **WHEN** an incoming XMPP message is received
- **THEN** the system SHALL store the message in the local database with status `sent`

#### Scenario: History survives restart
- **WHEN** the user closes and reopens the app
- **THEN** the system SHALL load previously persisted messages from the local database

### Requirement: Offline message queue with retry
The system SHALL queue outgoing messages that fail to send and retry them when connectivity is restored.

#### Scenario: Failed message queued
- **WHEN** an outgoing message fails to send via XMPP
- **THEN** the system SHALL mark the message status as `failed` in the local database and retain it for retry

#### Scenario: Retry on reconnect
- **WHEN** the XMPP connection is re-established after a disconnect
- **THEN** the system SHALL retry sending all messages with status `failed` or `pending`

#### Scenario: Retry limit reached
- **WHEN** a message has been retried 3 times and continues to fail
- **THEN** the system SHALL keep the message status as `failed` and NOT attempt further automatic retries

### Requirement: Message status transitions
The `MessageStatus` enum SHALL support the following values: `pending`, `sent`, `received`, `read`, `failed`. Status transitions SHALL be monotonic forward-only.

#### Scenario: Pending to sent
- **WHEN** an outgoing message is successfully sent via XMPP
- **THEN** the status SHALL change from `pending` to `sent`

#### Scenario: Sent to received
- **WHEN** a XEP-0184 delivery receipt is received for a sent message
- **THEN** the status SHALL change from `sent` to `received`

#### Scenario: Received to read
- **WHEN** a XEP-0333 chat marker (`<displayed/>`) is received for a received message
- **THEN** the status SHALL change from `received` to `read`

#### Scenario: No backward transitions
- **WHEN** a message has status `read`
- **THEN** the system SHALL NOT change it to an earlier status

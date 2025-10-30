# Hangman Word Guessing Game 🎮

A fully-featured Hangman/Word Guessing game built with Flutter using proper state management. This game meets all the assignment requirements and includes modern UI design with engaging gameplay.

## 🎯 Assignment Compliance

### ✅ All Requirements Met:
- **State Management**: Uses `StatefulWidget` with proper state management
- **Wrong Guess Counter**: Shows number of wrong guesses starting from 0
- **Guess Limit**: Player loses after 6 wrong guesses
- **Win/Loss Display**: Clear indicators when player wins or loses
- **Play Again**: Button to start a new game with different words
- **Random Words**: Each game uses a different word from a large word bank
- **Guessed Letters Tracking**: Displays all previously guessed letters
- **Wrong Guess Counting**: Each incorrect letter counts as only 1 wrong guess
- **Letter Positioning**: Correct letters appear in all their positions
- **Multiple Occurrences**: Letters appearing multiple times are revealed simultaneously

## 🎮 Game Features

### Core Gameplay:
- **Word Bank**: 50+ programming and technology-related words
- **Visual Feedback**: Color-coded letters (green for correct, red for wrong)
- **Interactive Keyboard**: Full A-Z keyboard with click functionality
- **Text Input**: Alternative text input method for letter guessing
- **Real-time Updates**: Instant feedback on guesses

### UI/UX Features:
- **Dark Theme**: Modern dark theme with purple accents
- **Responsive Design**: Works on all screen sizes
- **Haptic Feedback**: Tactile response on guesses (mobile)
- **Smooth Animations**: Polished transitions and effects
- **Clear Status**: Always shows wrong guesses count and remaining guesses

### Game Flow:
1. **Start**: Random word selected automatically
2. **Guess**: Click keyboard letters or type in text field
3. **Feedback**: Immediate visual and haptic feedback
4. **Progress**: Watch word reveal as correct letters are guessed
5. **End**: Clear win/loss message with word revelation
6. **Restart**: Play again with new random word

## 🎨 Design Highlights

- **Professional Interface**: Clean, modern design
- **Color Coding**: Green/red system for letter status
- **Typography**: Clear, readable fonts with good spacing
- **Layout**: Organized sections for word, status, letters, and input
- **Accessibility**: High contrast and clear visual hierarchy

## 🏆 Assignment Requirements Verification

| Requirement | Implementation | Status |
|-------------|----------------|---------|
| Flutter with State Management | StatefulWidget with setState() | ✅ |
| No hangman drawing | Shows wrong guess counter instead | ✅ |
| 6 wrong guesses = loss | Implemented with _maxWrongGuesses = 6 | ✅ |
| WIN/LOST display | Clear messages with emojis | ✅ |
| Play again functionality | "Play Again" button starts new game | ✅ |
| Different word each game | Random selection from word list | ✅ |
| Display guessed letters | Color-coded list of all guessed letters | ✅ |
| Wrong letter = 1 wrong guess | Proper counting implemented | ✅ |
| Correct letters in positions | Updates all positions simultaneously | ✅ |
| Multiple letter occurrences | Reveals all instances at once | ✅ |

## 🛠️ Technical Implementation

### State Variables:
- `_currentWord`: The word to guess
- `_guessedWord`: Current state of guessed letters
- `_guessedLetters`: Set of all guessed letters
- `_wrongGuesses`: Set of incorrectly guessed letters
- `_wrongGuessCount`: Counter for wrong guesses
- `_gameWon`/`_gameLost`: Game state booleans

### Key Methods:
- `_startNewGame()`: Initializes new game state
- `_guessLetter()`: Processes letter guesses
- `_showMessage()`: Displays feedback to user
- Build methods for UI components

### Word Bank:
50+ technology and programming terms including:
- FLUTTER, PROGRAMMING, COMPUTER
- ALGORITHM, DATABASE, FUNCTION
- And many more!

## 🚀 How to Play

1. **Start**: A random word is selected automatically
2. **Guess**: Click on letters in the keyboard or type in the text field
3. **Watch**: Correct letters appear in their positions, wrong ones turn red
4. **Track**: Monitor your wrong guess count and remaining attempts
5. **Win**: Guess all letters before reaching 6 wrong guesses
6. **Restart**: Click "Play Again" to start with a new word

## 📱 Supported Platforms

- ✅ Web (Chrome, Firefox, Safari)
- ✅ Windows Desktop
- ✅ Android Mobile
- ✅ iOS Mobile
- ✅ macOS Desktop
- ✅ Linux Desktop

Perfect for classroom demonstrations and meets all Flutter development assignment requirements!
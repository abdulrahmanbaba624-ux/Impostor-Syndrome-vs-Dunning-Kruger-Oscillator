# Impostor Syndrome vs Dunning-Kruger Oscillator

A humorous yet insightful smart contract system that tracks developer confidence levels and productivity metrics using Clarity on the Stacks blockchain.

## Overview

This project implements a dual-contract system that gamifies the emotional roller coaster every developer experiences: the oscillation between "I'm a genius" moments and "I'm a complete fraud" realizations. Built with Clarity smart contracts, it provides a decentralized, immutable record of developer confidence patterns and their actual productivity indicators.

## Problem Statement

Developers constantly swing between two psychological states:
- **Impostor Syndrome**: The feeling of being a fraud despite competence
- **Dunning-Kruger Effect**: Overestimating one's abilities, especially when inexperienced

This system tracks these oscillations through measurable on-chain metrics, creating a transparent and entertaining view of the development journey.

## Architecture

The project consists of two independent smart contracts:

### 1. Stack Overflow Dependency Coefficient
Measures and tracks the true authorship distribution of code:
- Your original work (typically ~30%)
- Stack Overflow contributions (~40%)
- AI assistance (~20%)
- Prayers and luck (~10%)

**Key Features:**
- Record code authorship breakdowns
- Track individual developer patterns over time
- Calculate project-wide dependency scores
- Provide transparency about code origins

### 2. Tab Explosion Problem Avoidance Score
Quantifies the relationship between task complexity perception and browser tab proliferation:
- Counts open documentation tabs
- Correlates tab count with panic levels
- Tracks problem-solving patterns
- Measures documentation dependency

**Key Features:**
- Record tab counts for tasks
- Calculate average panic indicators
- Track personal productivity patterns
- Identify when simple tasks spiral out of control

## Technical Details

### Built With
- **Clarity Language**: Stacks blockchain smart contract language
- **Clarinet**: Development and testing framework
- **Stacks Blockchain**: Decentralized execution environment

### Contract Specifications
- Pure Clarity implementation (no cross-contract calls)
- No trait dependencies
- Standalone contract execution
- Read/Write operations for data persistence
- Error handling and validation

## Use Cases

1. **Personal Development Tracking**: Monitor your coding journey and confidence patterns
2. **Team Analytics**: Aggregate team-wide metrics for retrospectives
3. **Hiring Insights**: Transparent view of real development processes
4. **Educational Tool**: Demonstrate blockchain capabilities with relatable concepts
5. **Community Building**: Share and compare experiences with other developers

## Data Structures

### Authorship Tracking
- Developer principal
- Original code percentage
- External dependency breakdown
- Timestamp records
- Project identifiers

### Tab Management
- Task complexity indicators
- Documentation tab counts
- Panic level calculations
- Resolution time tracking
- Historical patterns

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment
- Node.js for testing utilities

### Installation
```bash
# Clone the repository
git clone https://github.com/abdulrahmanbaba624-ux/Impostor-Syndrome-vs-Dunning-Kruger-Oscillator.git

# Navigate to project directory
cd Impostor-Syndrome-vs-Dunning-Kruger-Oscillator

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing
```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

## Contract Functions

### Stack Overflow Dependency Coefficient
- `record-authorship`: Log code authorship breakdown
- `get-developer-stats`: Retrieve developer's historical data
- `calculate-dependency-score`: Compute overall dependency metrics
- `update-percentages`: Modify authorship distribution

### Tab Explosion Problem Avoidance Score
- `record-task-tabs`: Log tab count for a task
- `get-panic-level`: Calculate current panic indicator
- `get-average-tabs`: Retrieve historical averages
- `mark-task-complete`: Record task resolution

## Security Considerations

- Immutable records once written
- Principal-based access control
- Input validation on all functions
- Overflow protection on calculations
- Gas optimization for efficiency

## Roadmap

- [x] Core contract implementation
- [x] Basic data structures
- [ ] Advanced analytics functions
- [ ] Web interface for visualization
- [ ] Integration with GitHub APIs
- [ ] Community leaderboards
- [ ] NFT achievements for milestones

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Every developer who's ever had 47 tabs open trying to fix a CSS alignment issue
- Stack Overflow community for unknowingly contributing to 40% of all code
- The AI assistants who pretend they didn't just make up that function name
- Coffee, for being the true 11th commandment of programming

## Contact

Project Link: [https://github.com/abdulrahmanbaba624-ux/Impostor-Syndrome-vs-Dunning-Kruger-Oscillator](https://github.com/abdulrahmanbaba624-ux/Impostor-Syndrome-vs-Dunning-Kruger-Oscillator)

---

*"First you think you know everything, then you realize you know nothing, then you ship the code anyway."* - Every Developer Ever

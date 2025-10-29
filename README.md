# AstroDEX - Decentralized Exchange with FHE Support

AstroDEX is a modern, secure decentralized exchange (DEX) built with privacy-preserving features using Fully Homomorphic Encryption (FHE). The platform offers a sleek dark space theme interface for trading cryptocurrencies with enhanced privacy.

## Features

- 🌌 Modern dark space theme UI
- 🔒 Privacy-preserving trading with FHE
- 💱 Token swapping functionality
- 📊 Real-time price tracking
- 🎯 Limit and market order support
- 📱 Responsive design
- 🔐 Secure wallet integration
- 📈 Analytics dashboard
- 💼 Portfolio management

## Tech Stack

- **Frontend:**
  - React
  - TypeScript
  - Vite
  - Tailwind CSS
  - Radix UI Components
  - React Query

- **Backend:**
  - Node.js
  - Express
  - FHE.js
  - Drizzle ORM
  - WebSocket

## Prerequisites

- Node.js (v18 or higher)
- npm or yarn
- A modern web browser
- Crypto wallet (e.g., MetaMask)

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/fayed88/Dex_FHE.git
   cd ZamaDappBuilder
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Set up environment variables**
   Create a `.env` file in the root directory:
   ```env
   DATABASE_URL=your_database_url
   NODE_ENV=development
   ```

4. **Run the development server**
   ```bash
   npm run dev
   ```

   This will start both the frontend and backend servers:
   - Frontend: http://localhost:5173
   - Backend: http://localhost:5000

## Project Structure

```
ZamaDappBuilder/
├── client/                 # Frontend React application
│   ├── src/
│   │   ├── components/    # UI components
│   │   ├── hooks/        # Custom React hooks
│   │   ├── lib/          # Utility functions
│   │   └── pages/        # Page components
├── server/                # Backend Express server
│   ├── fhevm.ts          # FHE implementation
│   ├── routes.ts         # API routes
│   └── storage.ts        # Database interactions
└── shared/               # Shared types and utilities
```

## Features in Detail

### Swap Interface
- Token selection with popular pairs
- Real-time price updates
- Market and limit order types
- Slippage tolerance settings
- Transaction confirmation modal

### Privacy Features
- FHE-powered transaction privacy
- Encrypted order books
- Private token balances
- Secure swap execution

### Portfolio Management
- Token balance tracking
- Transaction history
- Performance analytics
- Position monitoring

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Security

- All sensitive operations are protected by FHE
- Regular security audits
- Open-source for community review

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support, please open an issue in the GitHub repository or contact the development team.

## Acknowledgments

- Zama FHE technology
- Ethereum community
- Open-source contributors

---

Built with ❤️ by the AstroDEX team
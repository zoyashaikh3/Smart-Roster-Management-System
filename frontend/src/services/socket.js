import { io } from 'socket.io-client';

const PROD_SOCKET_URL = 'https://smart-roster-management-system-w6kc.onrender.com';
const rawSocketUrl = import.meta.env.VITE_SOCKET_URL;
const SOCKET_URL =
  rawSocketUrl && !rawSocketUrl.includes('your-render-backend')
    ? rawSocketUrl
    : import.meta.env.PROD
      ? PROD_SOCKET_URL
      : 'http://localhost:5000';

let socketInstance = null;

export const getSocket = () => {
  if (!socketInstance) {
    socketInstance = io(SOCKET_URL, {
      transports: ['websocket', 'polling'],
      autoConnect: true,
      reconnection: true,
      reconnectionAttempts: Infinity,
      reconnectionDelay: 1000,
    });
  }
  return socketInstance;
};

export const disconnectSocket = () => {
  if (socketInstance) {
    socketInstance.disconnect();
    socketInstance = null;
  }
};

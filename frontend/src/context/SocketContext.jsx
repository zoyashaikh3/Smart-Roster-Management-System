import React, { createContext, useContext, useEffect, useState } from 'react';
import { getSocket } from '../services/socket';

const SocketContext = createContext(null);

export const ALL_SYNC_EVENTS = [
  'employee_created',
  'employee_updated',
  'employee_deactivated',
  'pod_updated',
  'brand_created',
  'brand_updated',
  'process_updated',
  'assignment_updated',
  'working_rule_updated',
  'availability_updated',
  'leave_approved',
  'roster_generated',
  'roster_updated',
  'roster_validated',
  'conflict_created',
  'roster_published',
];

export const SocketProvider = ({ children }) => {
  const [connected, setConnected] = useState(false);
  const [lastEvent, setLastEvent] = useState(null);

  useEffect(() => {
    const socket = getSocket();

    const onConnect = () => setConnected(true);
    const onDisconnect = () => setConnected(false);

    socket.on('connect', onConnect);
    socket.on('disconnect', onDisconnect);
    setConnected(socket.connected);

    const eventHandlers = {};
    ALL_SYNC_EVENTS.forEach((evt) => {
      const handler = (payload) => {
        setLastEvent({ name: evt, payload, timestamp: Date.now() });
      };
      eventHandlers[evt] = handler;
      socket.on(evt, handler);
    });

    return () => {
      socket.off('connect', onConnect);
      socket.off('disconnect', onDisconnect);
      ALL_SYNC_EVENTS.forEach((evt) => {
        socket.off(evt, eventHandlers[evt]);
      });
    };
  }, []);

  return (
    <SocketContext.Provider value={{ connected, lastEvent }}>
      {children}
    </SocketContext.Provider>
  );
};

export const useSocketSync = (events, onSync) => {
  const { lastEvent, connected } = useContext(SocketContext);

  useEffect(() => {
    if (!lastEvent || !onSync) return;
    if (!events || events.length === 0 || events.includes(lastEvent.name)) {
      onSync(lastEvent);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [lastEvent]);

  return { connected, lastEvent };
};

export const useSocketStatus = () => useContext(SocketContext);

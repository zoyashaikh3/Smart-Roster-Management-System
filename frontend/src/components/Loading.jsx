import React from 'react';
import { Loader2 } from 'lucide-react';

const Loading = ({ message = 'Loading data from PostgreSQL...' }) => (
  <div className="flex flex-col items-center justify-center py-12 text-slate-500">
    <Loader2 className="w-7 h-7 animate-spin text-blue-600 mb-2" />
    <p className="text-sm font-medium">{message}</p>
  </div>
);

export default Loading;

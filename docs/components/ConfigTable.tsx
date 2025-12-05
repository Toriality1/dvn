import React from 'react';
import { TableRow } from '../types';
import { StatusBadge } from './StatusBadge';

interface ConfigTableProps {
  headers?: string[];
  rows?: TableRow[];
}

export const ConfigTable: React.FC<ConfigTableProps> = ({ headers, rows }) => {
  if (!rows || rows.length === 0) return null;

  return (
    <div className="overflow-x-auto my-6 rounded-lg border border-slate-200 shadow-sm bg-white">
      <table className="w-full text-sm text-left">
        <thead className="bg-slate-50 text-slate-500 uppercase font-semibold text-xs border-b border-slate-200">
          <tr>
            {headers?.map((header, index) => (
              <th key={index} className="px-6 py-3 whitespace-nowrap">
                {header}
              </th>
            ))}
          </tr>
        </thead>
        <tbody className="divide-y divide-slate-100">
          {rows.map((row, idx) => (
            <tr key={idx} className="hover:bg-slate-50 transition-colors">
              <td className="px-6 py-4 font-mono text-indigo-600 font-medium">
                {row.entry}
              </td>
              {row.type && (
                <td className="px-6 py-4 text-slate-600">
                  <span className="px-2 py-0.5 bg-slate-100 rounded text-slate-700 font-mono text-xs border border-slate-200">
                    {row.type}
                  </span>
                </td>
              )}
              {row.default && (
                <td className="px-6 py-4 text-slate-600 font-mono text-xs">
                  {row.default}
                </td>
              )}
              {row.soundId && (
                <td className="px-6 py-4 text-slate-600 font-mono text-xs">
                  {row.soundId}
                </td>
              )}
              <td className="px-6 py-4 text-slate-600 min-w-[200px]">
                {row.description}
              </td>
              <td className="px-6 py-4">
                <StatusBadge implemented={row.implemented} />
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};
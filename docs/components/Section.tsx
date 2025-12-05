import React from 'react';
import { SectionData } from '../types';
import { ConfigTable } from './ConfigTable';
import { CodeBlock } from './CodeBlock';

interface SectionProps {
  data: SectionData;
}

export const Section: React.FC<SectionProps> = ({ data }) => {
  return (
    <div id={data.id} className="mb-12 scroll-mt-24">
      <h3 className="text-2xl font-bold text-slate-900 mb-4 flex items-center">
        <span className="bg-indigo-600 w-1.5 h-6 rounded-full mr-3 block"></span>
        {data.title}
      </h3>
      
      {data.description && (
        <p className="text-slate-600 mb-6 leading-relaxed max-w-4xl">
          {data.description}
        </p>
      )}

      {data.codeBlock && <CodeBlock code={data.codeBlock} />}
      
      <ConfigTable headers={data.tableHeaders} rows={data.rows} />
    </div>
  );
};
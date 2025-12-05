import React from 'react';
import { DocCategory } from '../types';

interface SidebarProps {
  data: DocCategory[];
  isOpen: boolean;
  onClose: () => void;
}

export const Sidebar: React.FC<SidebarProps> = ({ data, isOpen, onClose }) => {
  const scrollToSection = (id: string) => {
    const element = document.getElementById(id);
    if (element) {
      element.scrollIntoView({ behavior: 'smooth' });
      // On mobile, close sidebar after clicking
      if (window.innerWidth < 1024) {
        onClose();
      }
    }
  };

  return (
    <>
      {/* Mobile Backdrop */}
      <div 
        className={`fixed inset-0 bg-slate-900/50 z-40 lg:hidden transition-opacity duration-300 ${isOpen ? 'opacity-100' : 'opacity-0 pointer-events-none'}`}
        onClick={onClose}
      />

      {/* Sidebar Container */}
      <aside className={`
        fixed top-0 left-0 bottom-0 z-50 w-72 bg-slate-900 text-slate-300 overflow-y-auto 
        transform transition-transform duration-300 ease-in-out lg:translate-x-0 lg:static lg:h-screen
        border-r border-slate-800
        ${isOpen ? 'translate-x-0' : '-translate-x-full'}
      `}>
        <div className="p-6">
          <h1 className="text-xl font-bold text-white mb-2 tracking-tight">DVN Script</h1>
          <p className="text-xs text-slate-500 uppercase tracking-widest font-semibold mb-8">INI Reference v1.0</p>
          
          <nav className="space-y-8">
            {data.map((category) => (
              <div key={category.id}>
                <h4 className="text-sm font-bold text-white uppercase tracking-wider mb-3">
                  {category.title}
                </h4>
                <ul className="space-y-1 border-l border-slate-700 ml-1">
                  {category.sections.map((section) => (
                    <li key={section.id}>
                      <button
                        onClick={() => scrollToSection(section.id)}
                        className="block w-full text-left pl-4 py-1.5 text-sm hover:text-white hover:border-l hover:border-indigo-500 -ml-px border-l border-transparent transition-all"
                      >
                        {section.title}
                      </button>
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </nav>
        </div>
      </aside>
    </>
  );
};
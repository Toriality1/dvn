import React, { useState } from 'react';
import { docData } from './data';
import { Sidebar } from './components/Sidebar';
import { Section } from './components/Section';

function App() {
  const [isSidebarOpen, setIsSidebarOpen] = useState(false);
  const [searchTerm, setSearchTerm] = useState('');

  const toggleSidebar = () => setIsSidebarOpen(!isSidebarOpen);

  // Filter logic for search
  const filteredData = docData.map(category => ({
    ...category,
    sections: category.sections.filter(section => {
      const matchesSearch = 
        section.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
        section.description?.toLowerCase().includes(searchTerm.toLowerCase()) ||
        section.rows?.some(row => row.entry.toLowerCase().includes(searchTerm.toLowerCase()));
      return matchesSearch;
    })
  })).filter(category => category.sections.length > 0);

  return (
    <div className="flex min-h-screen bg-slate-50">
      <Sidebar 
        data={docData} 
        isOpen={isSidebarOpen} 
        onClose={() => setIsSidebarOpen(false)} 
      />

      <div className="flex-1 flex flex-col h-screen overflow-hidden">
        {/* Header */}
        <header className="bg-white border-b border-slate-200 h-16 flex items-center justify-between px-4 lg:px-8 z-30 shrink-0">
          <div className="flex items-center">
            <button 
              onClick={toggleSidebar}
              className="lg:hidden mr-4 p-2 rounded-md text-slate-500 hover:bg-slate-100"
            >
              <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M4 6h16M4 12h16M4 18h16" />
              </svg>
            </button>
            <div className="relative max-w-md w-full md:w-96">
              <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                <svg className="h-5 w-5 text-slate-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
                </svg>
              </div>
              <input
                type="text"
                className="block w-full pl-10 pr-3 py-2 border border-slate-200 rounded-md leading-5 bg-slate-50 placeholder-slate-400 focus:outline-none focus:bg-white focus:ring-1 focus:ring-indigo-500 focus:border-indigo-500 sm:text-sm transition-colors"
                placeholder="Search keys, descriptions..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
              />
            </div>
          </div>
          
          <div className="flex items-center space-x-4">
             <a href="#" className="text-sm font-medium text-indigo-600 hover:text-indigo-500 hidden sm:block">
               Documentation Support
             </a>
          </div>
        </header>

        {/* Main Content Area */}
        <main className="flex-1 overflow-y-auto bg-slate-50 p-4 lg:p-12 scroll-smooth">
          <div className="max-w-5xl mx-auto pb-20">
            {filteredData.length === 0 ? (
              <div className="text-center py-20">
                <div className="inline-flex items-center justify-center w-16 h-16 rounded-full bg-slate-100 mb-4">
                  <svg className="w-8 h-8 text-slate-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M9.172 16.172a4 4 0 015.656 0M9 10h.01M15 10h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                  </svg>
                </div>
                <h3 className="text-lg font-medium text-slate-900">No results found</h3>
                <p className="mt-1 text-slate-500">Try adjusting your search terms.</p>
              </div>
            ) : (
              filteredData.map((category) => (
                <div key={category.id} className="mb-16">
                   <h2 className="text-xl font-semibold text-slate-400 uppercase tracking-widest mb-8 border-b border-slate-200 pb-2">
                    {category.title}
                  </h2>
                  {category.sections.map((section) => (
                    <Section key={section.id} data={section} />
                  ))}
                </div>
              ))
            )}
          </div>
        </main>
      </div>
    </div>
  );
}

export default App;
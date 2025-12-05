export type TableRow = {
  entry: string;
  type: string;
  default?: string;
  description: string;
  implemented: boolean;
  soundId?: string; // Specific to Outcomes
};

export type SectionData = {
  id: string;
  title: string;
  description?: string;
  codeBlock?: string;
  tableHeaders?: string[];
  rows?: TableRow[];
  subSections?: SectionData[];
};

export type DocCategory = {
  id: string;
  title: string;
  sections: SectionData[];
};
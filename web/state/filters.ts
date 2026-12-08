import { createSlice, type PayloadAction } from "@reduxjs/toolkit";

export type Filters = { name: string; rangeMinutes: number };

// Redux Toolkit appears in exactly one feature: the dashboard filters.
const slice = createSlice({
  name: "filters",
  initialState: { name: "all", rangeMinutes: 15 } as Filters,
  reducers: {
    setName: (s, a: PayloadAction<string>) => { s.name = a.payload; },
    setRange: (s, a: PayloadAction<number>) => { s.rangeMinutes = a.payload; },
  },
});

export const { setName, setRange } = slice.actions;
export default slice.reducer;

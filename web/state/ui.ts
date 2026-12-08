import { create } from "zustand";

// UI-only state lives in Zustand: here, whether the live refresh is paused.
type Ui = { paused: boolean; toggle: () => void };
export const useUi = create<Ui>((set) => ({ paused: false, toggle: () => set((s) => ({ paused: !s.paused })) }));

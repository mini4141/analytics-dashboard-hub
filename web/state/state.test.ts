import { describe, expect, it } from "vitest";
import reducer, { setName, setRange } from "./filters";
import { useUi } from "./ui";

describe("state", () => {
  it("Redux filters slice updates name and range", () => {
    const s = reducer(reducer(undefined, setName("error")), setRange(60));
    expect(s).toEqual({ name: "error", rangeMinutes: 60 });
  });

  it("Zustand store toggles the live refresh", () => {
    expect(useUi.getState().paused).toBe(false);
    useUi.getState().toggle();
    expect(useUi.getState().paused).toBe(true);
  });
});

import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { EventsChart } from "./EventsChart";
import { FilterBar } from "./FilterBar";
import { StatCard } from "./StatCard";

describe("shared components", () => {
  it("EventsChart draws one bar per point and exposes the total", () => {
    render(<EventsChart points={[{ t: "10:00", c: 5 }, { t: "10:01", c: 7 }]} />);
    const chart = screen.getByTestId("events-chart");
    expect(chart).toHaveAttribute("data-total", "12");
    expect(chart.querySelectorAll("rect")).toHaveLength(2);
  });

  it("FilterBar reports the chosen event name", () => {
    const onName = vi.fn();
    render(<FilterBar value={{ name: "all", rangeMinutes: 15 }} onName={onName} onRange={() => {}} />);
    fireEvent.change(screen.getByLabelText("Event"), { target: { value: "error" } });
    expect(onName).toHaveBeenCalledWith("error");
  });

  it("StatCard shows its value", () => {
    render(<StatCard id="v" label="Events" value={42} />);
    expect(screen.getByTestId("v")).toHaveTextContent("42");
  });
});

import type { Meta, StoryObj } from "@storybook/react";
import { EventsChart } from "./EventsChart";

const meta: Meta<typeof EventsChart> = { title: "Components/EventsChart", component: EventsChart };
export default meta;

const points = [12, 18, 15, 22, 30, 28, 35, 31, 26, 40, 38, 33].map((c, i) => ({ t: `10:${String(i).padStart(2, "0")}`, c }));

export const Default: StoryObj<typeof EventsChart> = { args: { points } };
export const Empty: StoryObj<typeof EventsChart> = { args: { points: [] } };

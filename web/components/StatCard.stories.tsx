import type { Meta, StoryObj } from "@storybook/react";
import { StatCard } from "./StatCard";

const meta: Meta<typeof StatCard> = { title: "Components/StatCard", component: StatCard };
export default meta;

export const Default: StoryObj<typeof StatCard> = { args: { label: "Events, last 15 min", value: 1240 } };

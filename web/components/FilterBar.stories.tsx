import type { Meta, StoryObj } from "@storybook/react";
import { FilterBar } from "./FilterBar";

const meta: Meta<typeof FilterBar> = { title: "Components/FilterBar", component: FilterBar };
export default meta;

export const Default: StoryObj<typeof FilterBar> = {
  args: { value: { name: "error", rangeMinutes: 60 }, onName: () => {}, onRange: () => {} },
};

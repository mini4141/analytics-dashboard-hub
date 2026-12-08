import type { Meta, StoryObj } from "@storybook/react";
import { Button } from "./Button";

const meta: Meta<typeof Button> = { title: "Components/Button", component: Button };
export default meta;

export const Primary: StoryObj<typeof Button> = { args: { children: "Send 1,000 error events" } };
export const Ghost: StoryObj<typeof Button> = { args: { children: "Pause live", variant: "ghost" } };

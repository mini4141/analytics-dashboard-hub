"use client";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useState } from "react";
import { Provider } from "react-redux";
import { makeStore } from "@/state/store";

export function Providers({ children }: { children: React.ReactNode }) {
  const [store] = useState(makeStore);
  const [client] = useState(() => new QueryClient());
  return (
    <Provider store={store}>
      <QueryClientProvider client={client}>{children}</QueryClientProvider>
    </Provider>
  );
}

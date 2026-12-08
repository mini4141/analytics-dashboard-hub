<script setup lang="ts">
import { onMounted, onUnmounted, ref } from "vue";

type Incident = { id: number; rule: string; opened_at: string; status: string; count: number };

const props = defineProps<{ api?: string }>();
const incidents = ref<Incident[]>([]);
let timer: ReturnType<typeof setInterval>;

async function load() {
  const res = await fetch(`${props.api ?? ""}/api/incidents`);
  incidents.value = (await res.json()).incidents;
}

onMounted(() => { load(); timer = setInterval(load, 2000); });
onUnmounted(() => clearInterval(timer));
</script>

<template>
  <div class="panel" data-testid="incident-panel">
    <p v-if="!incidents.length" class="empty">No incidents</p>
    <article v-for="i in incidents" :key="i.id" class="card" :class="i.status" data-testid="incident-card">
      <strong>{{ i.rule }}</strong>
      <span class="badge">{{ i.status }}</span>
      <div class="meta">{{ i.count }} events, opened {{ new Date(i.opened_at).toLocaleTimeString() }}</div>
    </article>
  </div>
</template>

<style>
.panel { display: grid; gap: 8px; font-family: ui-sans-serif, system-ui, sans-serif; }
.empty { color: #64748b; font-size: 14px; }
.card { border: 1px solid #e2e8f0; border-left: 4px solid #94a3b8; border-radius: 8px; background: #fff; padding: 10px 14px; }
.card.open { border-left-color: #dc2626; background: #fef2f2; }
.badge { margin-left: 8px; font-size: 11px; text-transform: uppercase; color: #475569; }
.meta { margin-top: 2px; font-size: 13px; color: #64748b; }
</style>

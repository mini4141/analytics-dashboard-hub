import { defineCustomElement } from "vue";
import IncidentPanel from "./IncidentPanel.ce.vue";

customElements.define("incident-panel", defineCustomElement(IncidentPanel));

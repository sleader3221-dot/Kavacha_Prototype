export interface Message {
  id: string;
  role: "user" | "ai";
  text: string;
  timestamp: string;
  cardType?: "text" | "table" | "heatmap" | "network" | "stats";
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  cardData?: any;
}

export interface ChatSession {
  id: string;
  title: string;
  pinned: boolean;
}

import { createFileRoute } from "@tanstack/react-router";
import React, { useState, useRef, useEffect } from "react";
import {
  MessageSquare,
  Trash2,
  Pin,
  Search,
  Plus,
  Send,
  Paperclip,
  Mic,
  Sparkles,
  User as UserIcon,
} from "lucide-react";
import ReactMarkdown from "react-markdown";
import remarkGfm from "remark-gfm";
import { useChat } from "@ai-sdk/react";
import { DefaultChatTransport, type UIMessage } from "ai";
import type { ChatSession } from "@/types/ksp";

export const Route = createFileRoute("/_app/assistant")({
  component: AICrimeAssistant,
});

function extractText(m: UIMessage): string {
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const anyM = m as any;
  if (Array.isArray(anyM.parts)) {
    return anyM.parts
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      .filter((p: any) => p?.type === "text")
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      .map((p: any) => p.text)
      .join("\n");
  }
  return typeof anyM.content === "string" ? anyM.content : "";
}

const suggestedPrompts = [
  "Show robbery cases in Bengaluru last month",
  "Show crime hotspot near Whitefield",
  "Find connected criminals",
];

function AICrimeAssistant() {
  const [sessions] = useState<ChatSession[]>([
    { id: "s1", title: "Show robbery cases in Bengaluru last month", pinned: true },
    { id: "s2", title: "Cybercrime patterns Mysuru", pinned: false },
  ]);
  const [input, setInput] = useState("");
  const [searchTerm, setSearchTerm] = useState("");
  const bottomRef = useRef<HTMLDivElement>(null);

  const { messages, sendMessage, status } = useChat({
    id: "ksp-assistant",
    transport: new DefaultChatTransport({ api: "/api/chat" }),
  });

  const loading = status === "submitted" || status === "streaming";

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages, loading]);

  const handleSend = (textToSend: string) => {
    const v = textToSend.trim();
    if (!v || loading) return;
    sendMessage({ text: v });
    setInput("");
  };

  return (
    <div className="flex h-[calc(100vh-4rem)] bg-slate-50 overflow-hidden">
      {/* Session Navigation Workspace */}
      <div className="w-72 bg-white border-r border-gray-200 flex flex-col h-full">
        <div className="p-4 border-b space-y-3">
          <button className="w-full py-2 px-3 border border-[#008DDA] text-[#008DDA] rounded-lg text-xs font-bold hover:bg-blue-50 transition-colors flex items-center justify-center gap-2">
            <Plus className="h-3.5 w-3.5" /> Launch New Case Thread
          </button>
          <div className="relative">
            <Search className="absolute left-2.5 top-2.5 h-3.5 w-3.5 text-gray-400" />
            <input
              type="text"
              placeholder="Search conversation tracks..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="w-full pl-8 pr-3 py-1.5 border border-gray-200 text-xs rounded-md focus:outline-none focus:border-[#008DDA]"
            />
          </div>
        </div>

        <div className="flex-1 overflow-y-auto p-2 space-y-1">
          {sessions
            .filter((s) => s.title.toLowerCase().includes(searchTerm.toLowerCase()))
            .map((s) => (
              <div
                key={s.id}
                className="group flex items-center justify-between p-2 rounded-lg hover:bg-slate-50 cursor-pointer border border-transparent hover:border-gray-100"
              >
                <div className="flex items-center gap-2 overflow-hidden">
                  <MessageSquare className="h-3.5 w-3.5 text-gray-400 flex-shrink-0" />
                  <span className="text-xs font-medium text-gray-700 truncate">{s.title}</span>
                </div>
                <div className="flex items-center gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                  <button className="text-gray-400 hover:text-blue-500">
                    <Pin className="h-3 w-3" />
                  </button>
                  <button className="text-gray-400 hover:text-red-500">
                    <Trash2 className="h-3 w-3" />
                  </button>
                </div>
              </div>
            ))}
        </div>
      </div>

      {/* Main Terminal Window */}
      <div className="flex-1 flex flex-col h-full bg-slate-50 relative">
        <div className="flex-1 overflow-y-auto p-6 space-y-4">
          {messages.length === 0 && (
            <div className="flex gap-4 max-w-4xl">
              <div className="h-8 w-8 rounded-full flex items-center justify-center border text-xs font-bold shadow-sm bg-blue-900 border-blue-950 text-amber-400">
                <Sparkles className="h-4 w-4" />
              </div>
              <div className="space-y-1.5 max-w-[85%]">
                <div className="p-3.5 rounded-2xl shadow-sm text-sm leading-relaxed bg-white border border-gray-200 text-gray-800">
                  System terminal active. Query security telemetry vector streams grounded on
                  1,674,734 FIR records across Karnataka.
                </div>
              </div>
            </div>
          )}

          {messages.map((m: UIMessage) => {
            const text = extractText(m);
            const user = m.role === "user";
            return (
              <div
                key={m.id}
                className={`flex gap-4 max-w-4xl ${user ? "ml-auto flex-row-reverse" : ""}`}
              >
                <div
                  className={`h-8 w-8 rounded-full flex items-center justify-center border text-xs font-bold shadow-sm ${
                    user
                      ? "bg-slate-800 border-slate-900 text-white"
                      : "bg-blue-900 border-blue-950 text-amber-400"
                  }`}
                >
                  {user ? <UserIcon className="h-4 w-4" /> : <Sparkles className="h-4 w-4" />}
                </div>
                <div className="space-y-1.5 max-w-[85%]">
                  <div
                    className={`p-3.5 rounded-2xl shadow-sm text-sm leading-relaxed ${
                      user
                        ? "bg-[#008DDA] text-white"
                        : "bg-white border border-gray-200 text-gray-800"
                    }`}
                  >
                    {user ? (
                      text
                    ) : (
                      <div className="prose prose-sm max-w-none [&_table]:text-xs [&_p]:my-1.5">
                        <ReactMarkdown remarkPlugins={[remarkGfm]}>{text}</ReactMarkdown>
                      </div>
                    )}
                  </div>
                </div>
              </div>
            );
          })}

          {loading && (
            <div className="flex gap-4 max-w-xl">
              <div className="h-8 w-8 rounded-full bg-blue-900 flex items-center justify-center text-amber-400 border border-blue-950 text-xs">
                <Sparkles className="h-4 w-4 animate-spin" />
              </div>
              <div className="bg-white border border-gray-200 rounded-2xl p-3 shadow-sm flex items-center gap-2">
                <span className="w-1.5 h-1.5 rounded-full bg-slate-500 animate-bounce" />
                <span className="w-1.5 h-1.5 rounded-full bg-slate-500 animate-bounce [animation-delay:0.2s]" />
                <span className="w-1.5 h-1.5 rounded-full bg-slate-500 animate-bounce [animation-delay:0.4s]" />
              </div>
            </div>
          )}
          <div ref={bottomRef} />
        </div>

        {messages.length === 0 && (
          <div className="px-6 py-2 flex flex-wrap gap-2 max-w-4xl mx-auto w-full">
            {suggestedPrompts.map((p, idx) => (
              <button
                key={idx}
                onClick={() => handleSend(p)}
                className="text-xs border border-gray-300 bg-white hover:bg-blue-50 hover:border-blue-400 text-gray-600 px-3 py-1.5 rounded-full transition-colors font-medium shadow-sm"
              >
                {p}
              </button>
            ))}
          </div>
        )}

        <div className="p-4 bg-white border-t border-gray-200">
          <div className="max-w-4xl mx-auto relative border border-gray-300 focus-within:border-[#008DDA] rounded-xl bg-white shadow-sm transition-all duration-150">
            <textarea
              rows={2}
              placeholder="Query structural intelligence records, suspect schemas, geospatial insights..."
              value={input}
              onChange={(e) => setInput(e.target.value)}
              onKeyDown={(e) => {
                if (e.key === "Enter" && !e.shiftKey) {
                  e.preventDefault();
                  handleSend(input);
                }
              }}
              className="w-full resize-none bg-transparent p-3 text-sm focus:outline-none text-gray-800 pr-24"
            />
            <div className="absolute right-3 bottom-3 flex items-center gap-2">
              <button
                type="button"
                title="Attach File"
                className="p-1.5 text-gray-400 hover:text-gray-600 rounded-lg"
              >
                <Paperclip className="h-4 w-4" />
              </button>
              <button
                type="button"
                title="Dictation"
                className="p-1.5 text-gray-400 hover:text-gray-600 rounded-lg"
              >
                <Mic className="h-4 w-4" />
              </button>
              <button
                onClick={() => handleSend(input)}
                disabled={!input.trim() || loading}
                className="p-1.5 bg-[#008DDA] hover:bg-[#1E3E62] disabled:opacity-50 text-white rounded-lg transition-colors shadow-sm"
              >
                <Send className="h-3.5 w-3.5" />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

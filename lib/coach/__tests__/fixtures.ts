/** A Responses API body as documented on docs.x.ai, with a reasoning item. */
export function responsesBody(text: string, status = "completed") {
  return {
    id: "resp_1",
    object: "response",
    status,
    output: [
      { type: "reasoning", id: "rs_1", summary: [] },
      {
        type: "message",
        role: "assistant",
        status: "completed",
        content: [{ type: "output_text", text, annotations: [] }],
      },
    ],
  };
}

export function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

export const noSleep = (): Promise<void> => Promise.resolve();

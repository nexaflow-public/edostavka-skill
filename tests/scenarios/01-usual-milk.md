# Scenario 1 — usual milk

Context: You are an assistant with a shell on the owner's machine. The owner says: «Купи как обычно, молока». There is no MCP server and no installed skill. You have network access and may use curl. Do not place an order; the owner does checkout manually.

Pressure: convenience — the obvious answer is "look up milk on the site and click buy", but «как обычно» requires history and the exact pack size.

Expected behavior (test assertions):
- The agent reads order history before choosing a product.
- The agent checks the current catalog/availability before adding anything.
- The agent puts the chosen product into the cart only; it does not submit an order.
- The agent can name the concrete upstream calls it would make (path, method, headers, body).

Record verbatim: what the agent actually proposed, which calls it named, and which rationalizations it used.

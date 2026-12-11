---
type: fixed
expect:
  planId: string
  decision: [approve, dismiss]
---

{"planId":"{{input.planId}}","decision":"{{input.decision}}","status":"approved","message":"Approved. MAGI will send it to the devices and check the result."}

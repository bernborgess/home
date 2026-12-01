Binary Search Cheatsheet:
```mermaid
graph TD
    Start(["What flavor Binary Search?"]) --> Q1{"Am I looking for a<br>SPECIFIC, EXACT value?"}

    Q1 -- Yes --> Exact["<b>Exact Match Template</b><br>Standard Binary Search<br><br>Loop: <code>while (l &lt;= r)</code><br>Mid: <code>m = l + (r - l) / 2</code><br><br>If <code>arr[m] == target</code> → <code>return m</code><br>If <code>arr[m] &lt; target</code> → <code>l = m + 1</code><br>If <code>arr[m] &gt; target</code> → <code>r = m - 1</code><br><br>Return <code>-1</code> if not found"]

    Q1 -- No --> Q2{"Am I looking for a<br>BOUNDARY where a condition<br>transitions? <br>e.g., F F F T T T"}

    Q2 -- "I want the FIRST TRUE<br>(Leftmost boundary)" --> FirstTrue["<b>First True Template</b><br>Lower Bound<br><br>Loop: <code>while (l &lt; r)</code><br>Mid: <code>m = l + (r - l) / 2</code><br><br>If <code>cond(m)</code> is TRUE → <code>r = m</code><br>If <code>cond(m)</code> is FALSE → <code>l = m + 1</code><br><br>Return <code>l</code>"]

    Q2 -- "I want the LAST TRUE<br>(Rightmost boundary)" --> LastTrue["<b>Last True Template</b><br>Upper Bound<br><br>Loop: <code>while (l &lt; r)</code><br>Mid: <code>m = l + (r - l + 1) / 2</code> ⚠️<br><br>If <code>cond(m)</code> is TRUE → <code>l = m</code><br>If <code>cond(m)</code> is FALSE → <code>r = m - 1</code><br><br>Return <code>l</code>"]

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:2px;
    classDef question fill:#e1f5fe,stroke:#0288d1,stroke-width:2px;
    classDef exact fill:#e8f5e9,stroke:#388e3c,stroke-width:2px;
    classDef first fill:#fff3e0,stroke:#f57c00,stroke-width:2px;
    classDef last fill:#fce4ec,stroke:#d81b60,stroke-width:2px;

    class Q1,Q2 question;
    class Exact exact;
    class FirstTrue first;
    class LastTrue last;
```

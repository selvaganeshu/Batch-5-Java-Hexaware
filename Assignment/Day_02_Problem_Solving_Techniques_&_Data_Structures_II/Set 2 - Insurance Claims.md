Insurance Claims Processing
1. Binary Search Tree for Claim IDs
A Binary Search Tree (BST) is used to store claim IDs and perform insertion, searching, and traversal operations.
Sample Claim IDs
50, 30, 70, 20, 40, 60, 80


Insertion Pseudocode
START

CREATE an empty BST

FUNCTION INSERT(root, claimID)

    IF root is NULL THEN
        CREATE a new node with claimID
        RETURN the new node
    END IF

    IF claimID == root.data THEN
        RETURN root
    ELSE IF claimID < root.data THEN
        root.left = INSERT(root.left, claimID)
    ELSE
        root.right = INSERT(root.right, claimID)
    END IF

    RETURN root

END FUNCTION

FOR each claimID in claimIDs
    root = INSERT(root, claimID)
END FOR

STOP


Searching Pseudocode
START

FUNCTION SEARCH(root, claimID)

    IF root is NULL THEN
        PRINT "Claim ID Not Found"
        RETURN FALSE
    END IF

    IF root.data == claimID THEN
        PRINT "Claim ID Found"
        RETURN TRUE
    ELSE IF claimID < root.data THEN
        RETURN SEARCH(root.left, claimID)
    ELSE
        RETURN SEARCH(root.right, claimID)
    END IF

END FUNCTION

STOP


Traversal Pseudocode
START

FUNCTION INORDER(root)
    IF root is not NULL THEN
        INORDER(root.left)
        PRINT root.data
        INORDER(root.right)
    END IF
END FUNCTION

FUNCTION PREORDER(root)
    IF root is not NULL THEN
        PRINT root.data
        PREORDER(root.left)
        PREORDER(root.right)
    END IF
END FUNCTION

FUNCTION POSTORDER(root)
    IF root is not NULL THEN
        POSTORDER(root.left)
        POSTORDER(root.right)
        PRINT root.data
    END IF
END FUNCTION

STOP


Dry Run
Inserted Claim IDs:
50, 30, 70, 20, 40, 60, 80

Inorder:
20, 30, 40, 50, 60, 70, 80

Preorder:
50, 30, 20, 40, 70, 60, 80

Postorder:
20, 40, 30, 60, 80, 70, 50

Search Claim ID: 60
Claim ID Found


Sample Output
Inorder Traversal:
20 30 40 50 60 70 80

Preorder Traversal:
50 30 20 40 70 60 80

Postorder Traversal:
20 40 30 60 80 70 50

Searching Claim ID: 60
Claim ID Found

Inorder Traversal gives Claim IDs in Sorted Order.


Time and Space Complexity
Operation	Time Complexity	Space Complexity
Insertion	O(log n) Average, O(n) Worst	O(h)
Searching	O(log n) Average, O(n) Worst	O(h)
Inorder	O(n)	O(h)
Preorder	O(n)	O(h)
Postorder	O(n)	O(h)
2. Hashing to Detect Duplicate or Near-Duplicate Claims
Hashing is used to identify duplicate claims using policy numbers and incident dates. Case differences and extra spaces are removed before comparing the claim details.
Normalization Pseudocode
START

FUNCTION NORMALIZE(policyNumber, incidentDate)

    policyNumber = REMOVE extra spaces from policyNumber
    policyNumber = CONVERT policyNumber to uppercase

    incidentDate = REMOVE extra spaces from incidentDate

    RETURN policyNumber + incidentDate

END FUNCTION

STOP


Insertion and Duplicate Detection Pseudocode
START

CREATE an empty HashMap

FUNCTION CHECK_CLAIM(policyNumber, incidentDate)

    key = NORMALIZE(policyNumber, incidentDate)

    IF HashMap contains key THEN
        PRINT "Duplicate Claim Detected"
    ELSE
        HashMap.put(key, claimDetails)
        PRINT "New Claim Registered"
    END IF

END FUNCTION

STOP


Collision Handling Pseudocode
START

CREATE a hash table with fixed size

FUNCTION INSERT(key, claimDetails)

    index = HASH(key) MOD tableSize

    FOR each entry in table[index]

        IF entry.key == key THEN
            PRINT "Duplicate Claim Detected"
            RETURN
        END IF

    END FOR

    ADD (key, claimDetails) to table[index]

END FUNCTION

STOP


Example Input
Claim 1:
Policy Number = POL123
Incident Date = 2026-12-20

Claim 2:
Policy Number = pol123
Incident Date = 2026-12-20

Claim 3:
Policy Number = POL456
Incident Date = 2026-12-21


Dry Run
Step 1:
POL123 + 2026-12-20
New Claim Registered

Step 2:
pol123 + 2026-12-20
Normalized Key:
POL123 + 2026-12-20

Duplicate Claim Detected

Step 3:
POL456 + 2026-12-21
New Claim Registered


Sample Output
Claim 1: New Claim Registered
Claim 2: Duplicate Claim Detected
Claim 3: New Claim Registered

Total Claims: 3
Unique Claims: 2
Duplicate Claims: 1


Collision Handling Example
Hash Function: index = key MOD 10

Key 101 → Index 1
Key 111 → Index 1

Bucket 1:
101 → 111


Both entries are stored in the same bucket using separate chaining. Actual duplicate detection is performed by comparing the normalized keys.
Time and Space Complexity
Operation	Average Time	Worst-case Time
Insertion	O(1)	O(n)
Searching	O(1)	O(n)
Duplicate Detection	O(1)	O(n)
Space Complexity: O(n)
3. Claim Approval Stages Using Directed Graph
A directed graph represents the different claim approval stages. BFS finds the shortest path between two stages, and DFS detects circular dependencies.
Graph Representation
Registration → Assessment
Assessment → Surveyor
Surveyor → Settlement


Graph Pseudocode
START

CREATE a directed graph

ADD vertices:
Registration, Assessment, Surveyor, Settlement

ADD edges:
Registration → Assessment
Assessment → Surveyor
Surveyor → Settlement

STOP


BFS-Based Shortest Path Pseudocode
START

FUNCTION BFS(graph, source, destination)

    CREATE an empty queue
    CREATE visited array
    CREATE parent array

    MARK source as visited
    ADD source to queue

    WHILE queue is not empty

        vertex = REMOVE front element from queue

        IF vertex == destination THEN
            BREAK
        END IF

        FOR each adjacent vertex

            IF adjacent vertex is not visited THEN

                MARK adjacent vertex as visited
                parent[adjacent vertex] = vertex
                ADD adjacent vertex to queue

            END IF

        END FOR

    END WHILE

    IF destination is not visited THEN
        PRINT "No Path Found"
        RETURN
    END IF

    TRACE parent array from destination to source
    PRINT the shortest path

END FUNCTION

STOP


DFS-Based Cycle Detection Pseudocode
START

CREATE visited array
CREATE recursionStack array

FUNCTION DFS(vertex)

    MARK vertex as visited
    MARK vertex in recursionStack

    FOR each adjacent vertex

        IF adjacent vertex is not visited THEN

            IF DFS(adjacent vertex) == TRUE THEN
                RETURN TRUE
            END IF

        ELSE IF adjacent vertex is in recursionStack THEN
            RETURN TRUE
        END IF

    END FOR

    REMOVE vertex from recursionStack

    RETURN FALSE

END FUNCTION

FOR each vertex in graph

    IF vertex is not visited THEN

        IF DFS(vertex) == TRUE THEN
            PRINT "Circular Dependency Detected"
            STOP
        END IF

    END IF

END FOR

PRINT "No Circular Dependency"

STOP


Dry Run
Source: Registration
Destination: Settlement

Step 1:
Visit Registration

Step 2:
Visit Assessment

Step 3:
Visit Surveyor

Step 4:
Visit Settlement

Shortest Path:
Registration → Assessment → Surveyor → Settlement


Circular Dependency Test
Registration → Assessment
Assessment → Surveyor
Surveyor → Settlement
Settlement → Assessment


Sample Output
BFS Shortest Path:

Registration → Assessment → Surveyor → Settlement

Shortest Path Found Successfully

DFS Cycle Detection:

Circular Dependency Detected


Time and Space Complexity
Operation	Time Complexity	Space Complexity
BFS Shortest Path	O(V + E)	O(V)
DFS Cycle Detection	O(V + E)	O(V)
4. Finding the Longest Run of Consecutive Days Using Sliding Window
The sliding window technique identifies the longest continuous sequence of days on which the number of claims exceeded 100.
Pseudocode
START

READ claimsPerDay[ ]

SET currentLength = 0
SET maxLength = 0
SET startIndex = -1
SET currentStart = 0

FOR i = 0 TO n - 1

    IF claimsPerDay[i] > 100 THEN

        IF currentLength == 0 THEN
            currentStart = i
        END IF

        currentLength = currentLength + 1

        IF currentLength > maxLength THEN
            maxLength = currentLength
            startIndex = currentStart
        END IF

    ELSE

        currentLength = 0

    END IF

END FOR

PRINT "Longest Consecutive Days:", maxLength

IF maxLength > 0 THEN
    PRINT "Starting Day:", startIndex + 1
    PRINT "Ending Day:", startIndex + maxLength
ELSE
    PRINT "No Days Exceeded 100 Claims"
END IF

STOP


Example Input
Claims Per Day:

[120, 130, 150, 90, 110, 140, 160, 170, 80, 120]


Dry Run
Day 1: 120 > 100 → Count = 1
Day 2: 130 > 100 → Count = 2
Day 3: 150 > 100 → Count = 3
Day 4: 90  ≤ 100 → Count = 0

Day 5: 110 > 100 → Count = 1
Day 6: 140 > 100 → Count = 2
Day 7: 160 > 100 → Count = 3
Day 8: 170 > 100 → Count = 4

Day 9: 80 ≤ 100 → Count = 0
Day 10: 120 > 100 → Count = 1

Maximum Consecutive Days = 4


Sample Output
Longest Consecutive Days: 4
Starting Day: 5
Ending Day: 8

Longest Claim Spike Period Found Successfully


Time and Space Complexity
- Time Complexity: O(n)
- Space Complexity: O(1)
5. Merging Two Sorted Claim Lists Using Two Pointers
The two-pointer technique merges two sorted claim ID lists into a single sorted list without performing additional sorting.
Pseudocode
START

READ claimList1[ ]
READ claimList2[ ]

SET i = 0
SET j = 0
CREATE an empty mergedList

WHILE i < length(claimList1) AND j < length(claimList2)

    IF claimList1[i] <= claimList2[j] THEN

        ADD claimList1[i] to mergedList
        i = i + 1

    ELSE

        ADD claimList2[j] to mergedList
        j = j + 1

    END IF

END WHILE

WHILE i < length(claimList1)

    ADD claimList1[i] to mergedList
    i = i + 1

END WHILE

WHILE j < length(claimList2)

    ADD claimList2[j] to mergedList
    j = j + 1

END WHILE

PRINT mergedList

STOP


Example Input
Regional Office 1:
[10, 30, 50, 70]

Regional Office 2:
[20, 40, 60, 80]


Dry Run
Step 1:
Compare 10 and 20
Add 10

Step 2:
Compare 30 and 20
Add 20

Step 3:
Compare 30 and 40
Add 30

Step 4:
Compare 50 and 40
Add 40

Step 5:
Compare 50 and 60
Add 50

Step 6:
Compare 70 and 60
Add 60

Step 7:
Compare 70 and 80
Add 70

Step 8:
Add remaining 80


Sample Output
Regional Office 1:
10 30 50 70

Regional Office 2:
20 40 60 80

Merged Sorted Claim List:
10 20 30 40 50 60 70 80

Lists Merged Successfully


Time and Space Complexity
- Time Complexity: O(n + m)
- Space Complexity: O(n + m)
Here, n and m represent the number of claims in the two regional lists.
Decision Table
Problem	Data Structure / Technique	Reason for Selection
Claim ID management	Binary Search Tree (BST)	Supports insertion, searching, and sorted traversal of claim IDs.
Duplicate claim detection	Hashing / HashMap	Identifies duplicate claims using normalized policy numbers and incident dates.
Claim approval stages	Directed Graph with BFS / DFS	Finds the shortest approval path and detects circular dependencies.
Claim spike identification	Sliding Window	Finds the longest consecutive sequence of days with claims exceeding 100.
Merging regional claim lists	Two Pointers	Merges two sorted lists into one sorted list without additional sorting.
Test Cases
Test Case	Input	Expected Output
BST Empty Input	No claim IDs	Empty BST
BST Search	Claim ID 60	Claim ID Found
Duplicate Claim	Same policy number and incident date	Duplicate Claim Detected
Different Claim	Different policy number	New Claim Registered
Graph Path	Registration to Settlement	Shortest Path Found
Graph Cycle	Settlement → Assessment	Circular Dependency Detected
Sliding Window	All claims below 100	No Days Exceeded 100 Claims
Two Pointers	Two empty lists	Empty Merged List

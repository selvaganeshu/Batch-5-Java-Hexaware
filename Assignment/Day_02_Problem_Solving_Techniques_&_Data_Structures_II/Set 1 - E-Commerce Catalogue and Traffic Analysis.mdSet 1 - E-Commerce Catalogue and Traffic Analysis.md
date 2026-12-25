E-Commerce Catalogue and Traffic Analysis
1. Binary Search Tree for Product Categories
A Binary Search Tree (BST) stores product categories in alphabetical order. It allows efficient insertion, searching, and traversal of category names.
Sample Categories (15 Categories)
Electronics, Clothing, Books, Furniture, Grocery,
Mobiles, Laptops, Shoes, Watches, Toys,
Beauty, Sports, Kitchen, Cameras, Accessories


Insertion Pseudocode
START

CREATE an empty BST

FUNCTION INSERT(root, category)

    IF root is NULL THEN
        CREATE a new node with category
        RETURN the new node
    END IF

    IF category is equal to root.data THEN
        RETURN root
    ELSE IF category is alphabetically smaller than root.data THEN
        root.left = INSERT(root.left, category)
    ELSE
        root.right = INSERT(root.right, category)
    END IF

    RETURN root

END FUNCTION

FOR each category in categories
    root = INSERT(root, category)
END FOR

STOP


Searching Pseudocode
START

FUNCTION SEARCH(root, category)

    IF root is NULL THEN
        PRINT "Category Not Found"
        RETURN FALSE
    END IF

    IF root.data is equal to category THEN
        PRINT "Category Found"
        RETURN TRUE
    ELSE IF category is alphabetically smaller than root.data THEN
        RETURN SEARCH(root.left, category)
    ELSE
        RETURN SEARCH(root.right, category)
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


Sample Output
Inorder Traversal:
Accessories, Beauty, Books, Cameras, Clothing,
Electronics, Furniture, Grocery, Kitchen, Laptops,
Mobiles, Shoes, Sports, Toys, Watches

Preorder Traversal:
Electronics, Clothing, Books, Beauty, Cameras,
Accessories, Furniture, Grocery, Mobiles, Laptops,
Kitchen, Shoes, Sports, Watches, Toys

Postorder Traversal:
Accessories, Cameras, Beauty, Books, Clothing,
Kitchen, Laptops, Mobiles, Grocery, Furniture,
Sports, Toys, Watches, Shoes, Electronics

Searching Category: Mobiles
Category Found


Time and Space Complexity
Operation	Time Complexity	Space Complexity
Insertion	O(log n) Average, O(n) Worst	O(h)
Searching	O(log n) Average, O(n) Worst	O(h)
Inorder Traversal	O(n)	O(h)
Preorder Traversal	O(n)	O(h)
Postorder Traversal	O(n)	O(h)


2. Hash Table with Chaining and Built-in HashMap
Hashing is used to find products quickly using their SKU numbers. Separate chaining handles collisions when multiple SKU values generate the same bucket index.
Insertion Pseudocode
START

CREATE a hash table with fixed size

FUNCTION INSERT(SKU, productDetails)

    index = SKU MOD tableSize

    FOR each entry in table[index]
        IF entry.SKU == SKU THEN
            UPDATE entry with productDetails
            RETURN
        END IF
    END FOR

    ADD (SKU, productDetails) to table[index]

END FUNCTION

STOP


Searching Pseudocode
START

FUNCTION SEARCH(SKU)

    index = SKU MOD tableSize

    FOR each entry in table[index]
        IF entry.SKU == SKU THEN
            PRINT entry.productDetails
            RETURN
        END IF
    END FOR

    PRINT "Product Not Found"

END FUNCTION

STOP


Collision Handling

Example:
Hash Function: index = SKU MOD 10

SKU 101 → Index 1
SKU 111 → Index 1
SKU 121 → Index 1

Bucket 1:
101 → 111 → 121


All three SKU values are stored in the same bucket using chaining.
Built-in HashMap Pseudocode
START

CREATE a HashMap

FUNCTION INSERT_PRODUCT(SKU, productDetails)

    HashMap.put(SKU, productDetails)

END FUNCTION

FUNCTION SEARCH_PRODUCT(SKU)

    IF HashMap contains SKU THEN
        PRINT HashMap.get(SKU)
    ELSE
        PRINT "Product Not Found"
    END IF

END FUNCTION

STOP


Lookup Time Comparison Pseudocode
START

CREATE 100,000 sample SKU records

INSERT all records into Custom Hash Table
INSERT all records into Built-in HashMap

SELECT a SKU for searching

START timer
SEARCH the SKU in Custom Hash Table
RECORD custom lookup time

START timer
SEARCH the same SKU in Built-in HashMap
RECORD HashMap lookup time

DISPLAY both lookup times
COMPARE the results

STOP


Sample Output
Total SKUs: 100000

Custom Hash Table:
SKU Found: 50125
Lookup Completed

Built-in HashMap:
SKU Found: 50125
Lookup Completed

Custom Hash Table Lookup Time: Recorded
HashMap Lookup Time: Recorded

Both methods successfully found the product.


Note: Actual lookup times depend on the system, implementation and execution conditions.
Time and Space Complexity
Operation	Custom Hash Table	HashMap
Insertion	O(1) Average	O(1) Average
Searching	O(1) Average	O(1) Average
Worst-case Searching	O(n)	O(n)
Space Complexity	O(n + m)	O(n)
Here, n represents the number of entries and m represents the number of buckets in the custom hash table.

3. Microservice Dependencies Using Graphs
A directed graph represents the dependency between different microservices. Each service is represented as a vertex, and the dependency between services is represented as a directed edge.
Example Graph
Cart → Pricing
Pricing → Inventory
Inventory → Payment
Payment → Notification
Cart → User
User → Notification


Graph Representation
Vertices:
Cart, Pricing, Inventory, Payment, User, Notification

Edges:
Cart → Pricing
Pricing → Inventory
Inventory → Payment
Payment → Notification
Cart → User
User → Notification


BFS-Based Topological Sorting Pseudocode
START

CREATE a directed graph of microservices

CALCULATE the indegree of every vertex

CREATE an empty queue
CREATE an empty deploymentList

FOR each vertex in graph
    IF indegree[vertex] == 0 THEN
        ADD vertex to queue
    END IF
END FOR

WHILE queue is not empty

    REMOVE the front vertex from queue
    ADD vertex to deploymentList

    FOR each adjacent vertex
        DECREASE its indegree by 1

        IF indegree of adjacent vertex == 0 THEN
            ADD adjacent vertex to queue
        END IF
    END FOR

END WHILE

IF size of deploymentList == total number of vertices THEN
    PRINT deploymentList
    PRINT "Valid Deployment Order"
ELSE
    PRINT "Circular Dependency Detected"
END IF

STOP


DFS-Based Topological Sorting Pseudocode
START

CREATE a visited array
CREATE an empty stack

FUNCTION DFS(vertex)

    MARK vertex as visited

    FOR each adjacent vertex
        IF adjacent vertex is not visited THEN
            DFS(adjacent vertex)
        END IF
    END FOR

    PUSH vertex into stack

END FUNCTION

FOR each vertex in graph
    IF vertex is not visited THEN
        DFS(vertex)
    END IF
END FOR

WHILE stack is not empty
    POP and PRINT the top element
END WHILE

STOP


Circular Dependency Detection Using DFS
START

CREATE visited array
CREATE recursionStack array

FUNCTION DETECT_CYCLE(vertex)

    MARK vertex as visited
    MARK vertex in recursionStack

    FOR each adjacent vertex

        IF adjacent vertex is not visited THEN
            IF DETECT_CYCLE(adjacent vertex) == TRUE THEN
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
        IF DETECT_CYCLE(vertex) == TRUE THEN
            PRINT "Circular Dependency Detected"
            STOP
        END IF
    END IF

END FOR

PRINT "No Circular Dependency"

STOP


Sample Output
BFS Topological Sorting:
Cart, Pricing, User, Inventory, Payment, Notification

Valid Deployment Order

DFS Topological Sorting:
Cart, User, Pricing, Inventory, Payment, Notification

Circular Dependency Test:

Cart → Pricing
Pricing → Inventory
Inventory → Cart

Circular Dependency Detected


Time and Space Complexity
Operation	Time Complexity	Space Complexity
BFS Topological Sorting	O(V + E)	O(V)
DFS Topological Sorting	O(V + E)	O(V)
Cycle Detection	O(V + E)	O(V)
Here, V represents vertices and E represents edges.

Reason for using Graph: Directed graphs represent microservice dependencies. BFS-based topological sorting produces a valid deployment order, while DFS detects circular dependencies.
4. Finding the Busiest 3-Hour Traffic Window Using Sliding Window
The sliding window technique identifies the continuous three-hour period with the highest number of requests. Since requests are recorded every minute, the window size is 180 minutes.
Pseudocode
START

READ requestsPerMinute[ ]

SET windowSize = 180

IF n < windowSize THEN
    PRINT "Insufficient Data"
    STOP
END IF

CALCULATE the sum of the first 180 elements

SET maxSum = windowSum
SET startIndex = 0

FOR i = windowSize TO n - 1

    windowSum = windowSum - requestsPerMinute[i - windowSize]
    windowSum = windowSum + requestsPerMinute[i]

    IF windowSum > maxSum THEN
        maxSum = windowSum
        startIndex = i - windowSize + 1
    END IF

END FOR

PRINT "Maximum Requests:", maxSum
PRINT "Starting Index:", startIndex
PRINT "Ending Index:", startIndex + windowSize - 1

STOP


Example Input
Requests Per Minute:
[10, 20, 30, 40, 50, 60, 70, 80, 90, 100]

Window Size: 3 (Illustrative Example)


Dry Run
Window 1: 10 + 20 + 30 = 60
Window 2: 20 + 30 + 40 = 90
Window 3: 30 + 40 + 50 = 120
Window 4: 40 + 50 + 60 = 150
Window 5: 50 + 60 + 70 = 180
Window 6: 60 + 70 + 80 = 210
Window 7: 70 + 80 + 90 = 240
Window 8: 80 + 90 + 100 = 270


Sample Output
Maximum Requests: 270
Starting Index: 7
Ending Index: 9

Busiest Window Found Successfully


Time and Space Complexity
- Time Complexity: O(n)
- Space Complexity: O(1)

5. Finding Gift-Card Pairs Using Two Pointers
The two-pointer technique finds all pairs of order values whose sum matches the given gift-card amount. It works efficiently because the order values are already sorted.
Pseudocode
START

READ sortedOrderValues[ ]
READ targetValue

SET left = 0
SET right = n - 1
SET pairFound = FALSE

WHILE left < right

    sum = sortedOrderValues[left] + sortedOrderValues[right]

    IF sum == targetValue THEN

        PRINT sortedOrderValues[left], sortedOrderValues[right]

        SET pairFound = TRUE

        left = left + 1
        right = right - 1

    ELSE IF sum < targetValue THEN

        left = left + 1

    ELSE

        right = right - 1

    END IF

END WHILE

IF pairFound == FALSE THEN
    PRINT "No Matching Pair Found"
END IF

STOP


Example Input
Sorted Order Values:
[10, 20, 30, 40, 50, 60, 70]

Gift Card Value:
80


Dry Run
Step 1:
Left = 10, Right = 70
Sum = 80
Pair Found: (10, 70)

Step 2:
Left = 20, Right = 60
Sum = 80
Pair Found: (20, 60)

Step 3:
Left = 30, Right = 50
Sum = 80
Pair Found: (30, 50)

Step 4:
Left = 40, Right = 40
Pointers meet. Stop.


Sample Output
Gift Card Value: 80

Matching Pairs:
(10, 70)
(20, 60)
(30, 50)

All Matching Pairs Found Successfully


Time and Space Complexity
- Time Complexity: O(n)
- Space Complexity: O(1), excluding output storage.
Reason for using Two Pointers: The two-pointer method uses the sorted order of values to find matching pairs without checking every possible combination. It takes O(n) time.
Decision Table
Problem	Data Structure / Technique	Reason for Selection
Product category management	Binary Search Tree (BST)	Supports insertion, searching, and alphabetical traversal of categories.
SKU identification	Hash Table with Chaining / HashMap	Provides fast product lookup and manages collisions.
Microservice deployment	Directed Graph with BFS / DFS	Finds a valid deployment sequence and detects circular dependencies.
Peak traffic identification	Sliding Window	Finds the maximum requests in a continuous three-hour period efficiently.
Gift-card pair identification	Two Pointers	Finds all matching pairs in a sorted list with fewer comparisons.

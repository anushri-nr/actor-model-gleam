Program Structure:

- The program consists of a boss actor and multiple worker actors, working together asynchronously to find all starting points of sequences of k consecutive integers (starting between 1 and N) where the sum of their squares is itself a perfect square.
Example: For N = 40 and k = 24, the program calculates the sum of squares for every sequence of 24 consecutive integers from 1 to 40. It then prints only those sums that are perfect squares.

- The program accepts two integer arguments: N and k. These are provided by the user after the gleam run command, where the first argument is N and the second is k. The input is validated for correctness, and if valid, the boss actor is initialized to begin processing.

- The boss actor manages the overall state and workload distribution. It dynamically divides the range [1,N] into work units, each of a predefined batch size. It then creates a number of worker actors which is decided based on the below equation:
worker_count = (N / worker_unit_size)

- The boss actor's 'assign_work' function assigns these work units to worker actors by sending them ranges to process. The boss actor keeps track of requests sent and results received. The worker actors each run the core computation asynchronously for the assigned range of starting points. For each start point in the given chunk, a worker:
  1. Computes the sum of squares of k consecutive integers beginning at start.
  2. Checks whether the calculated sum is a perfect square.
  3. Each worker returns the list of valid start points from its assigned chunk to the boss actor.

- The boss actor awaits the completion of all assigned work units. Once all results have been collected, it prints each result on a new line and then instructs all workers to terminate.

- The actor-based design ensures that the main actor is not blocked while workers run, enabling efficient utilization of resources for large values of N and k.

Determination of Work Unit Size:

- Our initial approach was to set the worker_unit_size constant for all N, but it was observed that 
  1. for N <= 1_000_000, a smaller batch size of 10 was most effective in balancing the overhead.
  2. for 1_000_000 < N <= 10_000_000, batch size of 1000 produced optimal CPU performance.
  3. for 10_000_000 < N <= 10_000_000_000, batch size of 10_000 efficiently distributed the workload across actors for faster computation.
  4. for N > 10_000_000_000, a large batch size of 100,000 is required to achieve peak CPU utilization. 

- This dynamically selected batch size is then compared to the value of k, and the larger of the two is used as the final batch size.

- Large values of N trigger high parallelization across many cores, whereas small values of N result in lower core usage as the reduced workload doesn't justify the overhead of massive parallelism.

The result of running the program for lukas 1000000 4:
![When N=1_000_000 and K=4](<Time for 1000000 4.png>)

User time : 1.56 s
Sys time : 1.10 s
CPU time = User time + Sys time
         = 1.56 s + 1.10 s
         = 2.66 s
Real time = 0.81 s
Ratio of CPU time to real time : 3.28

![Screenshot](<Time for 1_000_000 4.png>)


The largest problem we managed to solve:
- Our implementation efficiently handled the problem for N = 1_000_000_000 (1 billion) using 10_000 worker actors
- In a trial with k = 24, we observed parallelism across 6 CPU cores.

User time : 227.37 s
Sys time : 35.37 s
CPU time = User time + Sys time
         = 227.37 s + 35.37 s
         = 262.37 s
Real time = 42.56 s
Ratio of CPU time to real time : 6.17

![Screenshot](<Time for 1_000_000_000 24.png>)
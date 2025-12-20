using System;
using System.IO;
using System.Collections.Generic;

class Program
{
    private static readonly Dictionary<int, IDay> Days = new Dictionary<int, IDay>
    {
        { 1, new Day01() }
        // Add more days here as you implement them
    };

    static void Main(string[] args)
    {
        if (args.Length < 2)
        {
            Console.WriteLine("Usage: dotnet run <day> <part> [example]");
            Console.WriteLine("  day: Day number (1-25)");
            Console.WriteLine("  part: Part number (1 or 2)");
            Console.WriteLine("  example: Optional flag to use example input");
            return;
        }

        int day = int.Parse(args[0]);
        int part = int.Parse(args[1]);
        bool useExample = args.Length > 2 && args[2].ToLower() == "example";

        string dayStr = day.ToString("D2");
        string inputFile = useExample ? $"Inputs/Day{dayStr}/example.txt" : $"Inputs/Day{dayStr}/input.txt";

        if (!File.Exists(inputFile))
        {
            Console.WriteLine($"Error: Input file not found: {inputFile}");
            return;
        }

        string input = File.ReadAllText(inputFile).TrimEnd();

        if (!Days.ContainsKey(day))
        {
            Console.WriteLine($"Error: Day{dayStr} not implemented yet. Create Days/Day{dayStr}.cs and register it in Program.cs.");
            return;
        }

        IDay dayInstance = Days[day];
        string result = part == 1 ? dayInstance.SolvePart1(input) : dayInstance.SolvePart2(input);
        Console.WriteLine($"Day {day}, Part {part}: {result}");
    }
}
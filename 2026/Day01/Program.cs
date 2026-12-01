using AoC.Common;

var count = new Dictionary<string, int>();

foreach (var row in Input.ReadActual())
{
    if (!count.TryAdd(row, 1))
    {
        count[row]++;
    }
}

var sum1 = count.OrderByDescending(x => x.Value).Take(3).Select(kv => int.Parse(kv.Key)).Aggregate(1, (acc, cur) => acc * cur);
var sum2 = count.OrderBy(x => x.Value).Take(3).Select(kv => int.Parse(kv.Key)).Aggregate(1, (acc, cur) => acc * cur);

Console.WriteLine($"Part 1: {sum1}");
Console.WriteLine($"Part 2: {sum2}");
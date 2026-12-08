for ($counter = 0; $counter -lt 10; $counter++)
{
    $counter
}

$MyArray = "J", "o", "h", "n"
foreach ($Letter in $MyArray)
{
    $Letter
}

while($val -ne 3)
{
    $val++
    Write-Host $val
}

$a = 0 
do
{
    “Starting Loop $a”
    $a
    $a++
    “Now `$a is $a”
} until ($a -ge 5)
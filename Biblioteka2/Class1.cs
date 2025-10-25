using System;

namespace Biblioteka2
{
    public class Class1
    {

        public Class1()
        {
#if NET461
    Console.WriteLine("Konstruktor klasy Class1 z Biblioteka2 w NET 461");
#else
    Console.WriteLine("Konstruktor klasy Class1 z Biblioteka2 w NET 9");
#endif

        }

    }
}

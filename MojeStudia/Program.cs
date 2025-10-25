using Autofac;
using Biblioteka2;
using System;

class Program
{
    public static void Main(string[] args)
    {
        ContainerBuilder cb = new ContainerBuilder();
        cb.RegisterType<Kierownica>();
        cb.RegisterType<Auto>();
        var container = cb.Build();
        Auto objekt = new Auto(new Kierownica());
        var auto = container.Resolve<Auto>();
        Console.WriteLine("Hello, World!");
    }
}
// See https://aka.ms/new-console-template for more information


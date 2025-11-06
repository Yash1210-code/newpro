# Use the official .NET SDK image for building
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

# Copy csproj file and restore dependencies
COPY ["MyAlumniApp.csproj", "./"]
RUN dotnet restore "MyAlumniApp.csproj"

# Copy everything else and build
COPY . .
RUN dotnet build "MyAlumniApp.csproj" -c Release -o /app/build

# Publish the application
FROM build AS publish
RUN dotnet publish "MyAlumniApp.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Build runtime image
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app
EXPOSE 8080

# Copy published app
COPY --from=publish /app/publish .

# Set the entry point
ENTRYPOINT ["dotnet", "MyAlumniApp.dll"]


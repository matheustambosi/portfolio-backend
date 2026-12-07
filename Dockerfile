# Build: o SDK do .NET fica só neste estágio
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["AtletiGo/AtletiGo.csproj", "AtletiGo/"]
RUN dotnet restore "AtletiGo/AtletiGo.csproj"
COPY . .
RUN dotnet publish "AtletiGo/AtletiGo.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime: só o ASP.NET, rodando sem root
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app
EXPOSE 443
COPY --from=build /app/publish .
COPY --chown=app:app certificates/aspnetapp.pfx certificates/
USER $APP_UID
ENTRYPOINT ["dotnet", "AtletiGo.dll"]

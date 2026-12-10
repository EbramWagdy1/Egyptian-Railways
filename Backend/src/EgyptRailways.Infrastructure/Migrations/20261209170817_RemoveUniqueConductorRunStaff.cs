using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EgyptRailways.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class RemoveUniqueConductorRunStaff : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_ConductorAssignments_TrainRunId_StaffUserId",
                table: "ConductorAssignments");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateIndex(
                name: "IX_ConductorAssignments_TrainRunId_StaffUserId",
                table: "ConductorAssignments",
                columns: new[] { "TrainRunId", "StaffUserId" },
                unique: true);
        }
    }
}

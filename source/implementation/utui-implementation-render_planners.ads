--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  The render planner divides a redraw region into smaller regions so that
--  large areas can be rendered using small cell buffers.

pragma Restrictions (No_Elaboration_Code);

with uTUI.Canvases;
with uTUI.Cell_Buffers;
with uTUI.Rectangles;

package uTUI.Implementation.Render_Planners
  with Pure
is

   type Render_Planner
     (Buffer : not null access uTUI.Cell_Buffers.Static_Cell_Buffer'Class;
      Canvas : not null access uTUI.Canvases.Canvas'Class)
   is private;

   procedure Initialize
     (Self   : in out Render_Planner;
      Target : uTUI.Rectangles.Rectangle);
   --  Start a new traversal. Empty targets produce no areas.

   function Next
     (Self : in out Render_Planner;
      Area : out uTUI.Rectangles.Rectangle) return Boolean;
   --  Return the next area, traversing each vertical strip from top to
   --  bottom and strips from left to right, and configure Buffer for it.
   --  Return False and an empty area when traversal is complete or the
   --  buffer cannot hold any cells. Areas do not overlap.

private

   type Render_Planner
     (Buffer : not null access uTUI.Cell_Buffers.Static_Cell_Buffer'Class;
      Canvas : not null access uTUI.Canvases.Canvas'Class)
   is record
      Target        : uTUI.Rectangles.Rectangle;
      Cursor_Column : uTUI.Column_Coordinate := 0;
      Cursor_Row    : uTUI.Row_Coordinate    := 0;
      Strip_Width   : uTUI.Column_Extent     := 0;
      Strip_Height  : uTUI.Row_Extent        := 0;
      Done          : Boolean                := True;
   end record;

end uTUI.Implementation.Render_Planners;
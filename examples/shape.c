sumtype Shape {
    Circle { double radius; },
    Square { double side; },
};

int main(void) {
    Shape s = Circle{ .radius = 2.0 };
    return 0;
}
